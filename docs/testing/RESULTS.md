# Hasil Pengujian â€” NontonYuk

Tanggal pencatatan: 6 Desember 2026  
Jenis pengujian: eksekusi lokal pada workspace proyek, bukan GitHub Actions/CI.

## Ringkasan hasil yang tercatat

| Pemeriksaan | Perintah / cakupan | Hasil |
|---|---|---|
| Kelengkapan source dan konfigurasi Firebase | `python tools\verify_app.py` | **LULUS** â€” 42 file yang diwajibkan tersedia; Firebase Options bukan placeholder. |
| Analisis statis Flutter | `flutter analyze` | **LULUS** â€” `No issues found!` |
| Unit test Flutter | `flutter test` | **LULUS** â€” 12 test passed. |
| Firestore security rules | Firebase Emulator + `npm test --prefix firestore-tests` | **LULUS** â€” 9 test passed, 0 failed. |
| Build APK Android | `flutter build apk --release --split-per-abi` melalui `release.ps1` | **LULUS** â€” APK split ABI berhasil dibuat. |

## Cakupan security rules yang diuji

1. Owner dapat membuat dan membaca watchlist miliknya.
2. Guest tidak dapat membaca atau membuat dokumen watchlist.
3. Akun lain tidak dapat membaca, mengubah, atau menghapus data pemilik.
4. Owner dapat mengubah dan menghapus dokumen miliknya.
5. Field wajib yang hilang dan field tambahan ditolak.
6. Status, panjang catatan, dan rating yang tidak valid ditolak.
7. Ketidaksesuaian `showId` dengan document ID ditolak.
8. Timestamp yang dikendalikan klien saat create ditolak.
9. Update dengan nilai tidak valid, perubahan field immutable, atau timestamp non-server ditolak.

Perintah untuk mengulang pengujian rules dari root proyek:

```powershell
npm ci --prefix firestore-tests
firebase emulators:exec --only firestore --project demo-nontonyuk "npm test --prefix firestore-tests"
```

Pengujian rules menggunakan project demo di emulator dan tidak menulis ke Firestore produksi.

## Artefak build

Build split-per-ABI yang tercatat menghasilkan:

- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- `build/app/outputs/flutter-apk/app-x86_64-release.apk`

Untuk demo pada sebagian besar HP Android modern, gunakan APK ARM64.

## Batasan dan hal yang belum diklaim lulus

- Hive CE/offline caching dan penyimpanan preferensi tema Dark/Light belum diimplementasikan.
- Hasil di atas adalah hasil eksekusi lokal yang tercatat; belum diklaim sebagai hasil CI otomatis.
- Rencana pengujian manual/integrasi tetap perlu dilengkapi dengan bukti screenshot atau rekaman demo bila diminta penilai.