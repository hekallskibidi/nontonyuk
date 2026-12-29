# NontonYuk

NontonYuk adalah aplikasi Flutter untuk menemukan serial TV dan mengelola watchlist pribadi. Aplikasi mengambil katalog dan informasi serial dari TVMaze; aplikasi ini **bukan layanan streaming**.

## Fitur yang tersedia

- Katalog serial TV dari TVMaze.
- Pencarian dengan debounce dan pembatalan request sebelumnya.
- Filter genre di sisi aplikasi.
- Halaman detail serial, sinopsis yang disanitasi, dan daftar episode.
- Registrasi dan login menggunakan Firebase Authentication (email/password).
- Watchlist pribadi per akun menggunakan Cloud Firestore: tambah, baca secara realtime, ubah status/catatan, dan hapus.
- Proteksi akses halaman berdasarkan status autentikasi.
- Antarmuka dark bertema Neon Rush.

**Batasan implementasi:** Hive CE/offline caching dan pilihan tema Dark/Light belum diimplementasikan. NontonYuk berfokus pada discovery serial dan pencatatan watchlist, bukan pemutaran video.

## Teknologi

- Flutter dan Dart
- GetX dengan pola MVVM
- Dio dan TVMaze API
- Firebase Authentication
- Cloud Firestore
- Firebase Emulator Suite dan `@firebase/rules-unit-testing` untuk pengujian security rules

## Persyaratan

Siapkan Flutter SDK, Android SDK, Java/JDK yang kompatibel dengan Android Gradle Plugin, Git, Python 3, dan Firebase CLI. Node.js/npm diperlukan untuk menjalankan pengujian Firestore.

Package Android: `com.hekall.nontonyuk_app`  
Firebase project yang dikonfigurasi: `nontonyuk-b2d51`

## Menjalankan aplikasi

1. Clone repository dan masuk ke folder proyek.
2. Pastikan Firebase Authentication **Email/Password** aktif dan database Cloud Firestore tersedia pada project yang dikonfigurasi.
3. Install dependency dan jalankan pemeriksaan:

```powershell
flutter pub get
python tools\verify_app.py
flutter analyze
flutter test
flutter run
```

Konfigurasi Android Firebase dan `lib/firebase_options.dart` yang digunakan proyek sudah disertakan. Jangan menggantinya dengan placeholder. Jika memakai Firebase project sendiri, jalankan FlutterFire CLI untuk menghasilkan konfigurasi milik project tersebut dan perbarui konfigurasi Android terkait.

## Firestore security rules

Rules di `firestore.rules` membatasi akses ke dokumen `users/{uid}/watchlist/{showDocId}` milik pengguna yang sedang login. Rules juga memvalidasi skema, tipe/nilai field, ID dokumen, serta timestamp server.

Untuk memilih project Firebase yang sudah dikonfigurasi dan deploy rules (memerlukan akses ke project):

```powershell
firebase login
firebase use nontonyuk
firebase deploy --only firestore:rules
```

Jangan pernah commit service-account private key, password, atau signing keystore.

## Menjalankan pengujian security rules

Pengujian berjalan terhadap Firestore Emulator dengan project demo, bukan database produksi:

```powershell
npm ci --prefix firestore-tests
firebase emulators:exec --only firestore --project demo-nontonyuk "npm test --prefix firestore-tests"
```

Suite ini menguji akses owner/guest, isolasi antar-akun, operasi CRUD, validasi skema dan nilai, kecocokan ID dokumen, serta integritas timestamp. Lihat [laporan hasil pengujian](docs/testing/RESULTS.md) dan [rencana pengujian](docs/testing/test-plan.md).

## Build APK Android

Script berikut menjalankan pemeriksaan proyek, test Flutter, dan build APK split per ABI:

```powershell
.\release.ps1
```

Hasil build berada di `build/app/outputs/flutter-apk/`. APK ARM64 umumnya digunakan untuk sebagian besar perangkat Android modern. Opsi `-DeployFirestoreRules` menjalankan deploy rules; opsi `-InstallOnDevice` memasang APK ARM64 melalui ADB ke perangkat yang terhubung.

Build yang tersedia ditujukan untuk instalasi/demo kelas. Untuk distribusi publik, konfigurasi signing release yang dikelola dengan aman sebelum menerbitkan aplikasi.

## Struktur proyek

- `lib/app/core/`: binding, error, networking, tema, utilitas, dan widget bersama.
- `lib/app/data/`: model, data source TVMaze/Firestore, repository, dan layanan autentikasi.
- `lib/app/modules/`: shell, autentikasi, Home, Detail, dan Watchlist.
- `lib/app/routes/`: definisi route dan authentication middleware.
- `docs/`: wireframe, arsitektur, perencanaan, dan dokumentasi pengujian.
- `firestore-tests/`: pengujian Firestore security rules.
- `tools/`: pemeriksaan kelengkapan source.

## Atribusi

Metadata serial dan gambar diperoleh dari [TVMaze](https://www.tvmaze.com/). Aplikasi menyediakan atribusi ke TVMaze. Periksa ketentuan API dan atribusi TVMaze sebelum distribusi lebih lanjut.