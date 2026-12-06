param(
    [switch]$ConfigureFirebase,
    [switch]$InstallOnDevice,
    [switch]$DeployFirestoreRules
)
$ErrorActionPreference = 'Stop'
$ProjectRoot = $PSScriptRoot
Set-Location $ProjectRoot

function Require-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Command '$Name' tidak ditemukan. Install dan tambahkan ke PATH terlebih dahulu."
    }
}
function Invoke-Checked([string]$Name, [string[]]$Arguments) {
    Write-Host "`n> $Name $($Arguments -join ' ')" -ForegroundColor Cyan
    & $Name @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Perintah gagal ($LASTEXITCODE): $Name $($Arguments -join ' ')" }
}

Require-Command 'flutter'
Require-Command 'dart'
Require-Command 'python'

if (-not (Test-Path (Join-Path $ProjectRoot 'android'))) {
    Invoke-Checked 'powershell' @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $ProjectRoot 'bootstrap.ps1'))
}

$FirebaseOptions = Join-Path $ProjectRoot 'lib\firebase_options.dart'
$NeedsFirebase = -not (Test-Path $FirebaseOptions)
if (-not $NeedsFirebase) {
    $NeedsFirebase = (Select-String -Path $FirebaseOptions -Pattern 'GENERATED FILE PLACEHOLDER' -Quiet)
}
if ($ConfigureFirebase -or $NeedsFirebase) {
    if (-not (Get-Command flutterfire -ErrorAction SilentlyContinue)) {
        Invoke-Checked 'dart' @('pub','global','activate','flutterfire_cli')
        $PubBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
        if (Test-Path $PubBin) { $env:PATH = "$PubBin;$env:PATH" }
    }
    Require-Command 'flutterfire'
    Invoke-Checked 'flutterfire' @('configure','--platforms=android')
}

if (-not (Test-Path $FirebaseOptions)) { throw 'Firebase Options tidak dibuat. Jalankan flutterfire configure.' }
if (Select-String -Path $FirebaseOptions -Pattern 'GENERATED FILE PLACEHOLDER' -Quiet) {
    throw 'Firebase Options masih placeholder. Pilih project Firebase melalui flutterfire configure.'
}

Invoke-Checked 'flutter' @('pub','get')
Invoke-Checked 'dart' @('run','flutter_launcher_icons')
Invoke-Checked 'python' @('tools\verify_app.py')
Invoke-Checked 'flutter' @('analyze')
Invoke-Checked 'flutter' @('test')
Invoke-Checked 'flutter' @('build','apk','--release','--split-per-abi')

$ApkDir = Join-Path $ProjectRoot 'build\app\outputs\flutter-apk'
$Apks = @(Get-ChildItem -Path $ApkDir -Filter '*.apk' -ErrorAction Stop)
if ($Apks.Count -lt 1) { throw 'Build selesai tetapi file APK tidak ditemukan.' }
Write-Host "`nAPK berhasil dibuat:" -ForegroundColor Green
$Apks | ForEach-Object { Write-Host (" - " + $_.FullName) }

if ($DeployFirestoreRules) {
    Require-Command 'firebase'
    Invoke-Checked 'firebase' @('deploy','--only','firestore:rules')
}

if ($InstallOnDevice) {
    Require-Command 'adb'
    $Arm64 = Join-Path $ApkDir 'app-arm64-v8a-release.apk'
    if (-not (Test-Path $Arm64)) { throw "APK ARM64 tidak ditemukan: $Arm64" }
    $Devices = (& adb devices) | Select-String '\tdevice$'
    if (-not $Devices) { throw 'Tidak ada perangkat Android yang terhubung/authorized via ADB.' }
    Invoke-Checked 'adb' @('install','-r',$Arm64)
}
