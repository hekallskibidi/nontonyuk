$ErrorActionPreference = 'Stop'
$ProjectRoot = $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw 'Flutter tidak ditemukan di PATH. Install Flutter SDK dan jalankan flutter doctor terlebih dahulu.'
}
$AndroidDir = Join-Path $ProjectRoot 'android'
if (Test-Path $AndroidDir) {
    Write-Host 'Folder android/ sudah ada; tidak ditimpa.' -ForegroundColor Yellow
} else {
    $TempProject = Join-Path $env:TEMP ("nontonyuk_scaffold_" + [guid]::NewGuid().ToString('N'))
    try {
        flutter create --platforms android --org com.hekall --project-name nontonyuk_app $TempProject
        if ($LASTEXITCODE -ne 0) { throw 'flutter create gagal membuat Android scaffold.' }
        Copy-Item -Path (Join-Path $TempProject 'android') -Destination $AndroidDir -Recurse
        $LocalProps = Join-Path $AndroidDir 'local.properties'
        if (Test-Path $LocalProps) { Remove-Item $LocalProps -Force }
        $Manifest = Join-Path $AndroidDir 'app\src\main\AndroidManifest.xml'
        if (Test-Path $Manifest) {
            $Xml = Get-Content $Manifest -Raw
            if ($Xml -notmatch 'android.permission.INTERNET') {
                $Xml = [regex]::Replace($Xml, '(<manifest\b[^>]*>)', '$1' + [Environment]::NewLine + '    <uses-permission android:name="android.permission.INTERNET" />', 1)
            }
            $Xml = [regex]::Replace($Xml, 'android:label="[^"]*"', 'android:label="NontonYuk"', 1)
            Set-Content -Path $Manifest -Value $Xml -Encoding UTF8
        }
        Write-Host 'Android scaffold siap; label NontonYuk dan INTERNET permission diterapkan. lib/ dan pubspec.yaml tidak diubah.' -ForegroundColor Green
    }
    finally {
        if (Test-Path $TempProject) { Remove-Item $TempProject -Recurse -Force }
    }
}
Set-Location $ProjectRoot
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get gagal.' }
Write-Host 'Selanjutnya jalankan flutterfire configure untuk menghasilkan lib/firebase_options.dart.' -ForegroundColor Cyan
