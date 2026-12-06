# Checklist Penerimaan — NontonYuk v2.3.2
Centang hanya dengan bukti nyata (path screenshot/log/video). Kode sumber sudah dirakit; Flutter build/analyze/test dan integrasi Firebase masih perlu diverifikasi pada mesin lokal.

## Artefak perencanaan (R1)
- [ ] 5 SVG layar + states.svg + navigation-flow.svg valid XML • bukti: ____
- [ ] Diagram memuat 8 alur, termasuk guest direct route via AuthMiddleware (baris 5)
      dan authenticated direct route via onReady (baris 6) • ____
- [ ] contact-sheet.png memuat SELURUH panel (7 panel) • ____
- [ ] contact-sheet.html referensi valid • ____
- [ ] ZIP project berisi source, assets, docs, rules, dan scripts; tidak berisi credential Firebase atau signing key • ____
- [ ] Jalankan `bootstrap.ps1` untuk membuat Android scaffold tanpa menimpa `lib/` dan `pubspec.yaml` • ____
- [ ] Jalankan `flutterfire configure` untuk membuat `lib/firebase_options.dart` secara lokal • ____

## Visual
- [ ] Full Dark; tombol primary solid tanpa gradient; gradient hanya play mark • ____
- [ ] Poster 2:3 + fallback branded • ____
- [ ] "Rating tertinggi" bercaption "dari katalog yang dimuat" • ____
- [ ] Statistik dari Firestore; label Total / Sedang ditonton / Selesai • ____
- [ ] "Lupa password?" tidak tampil kecuali reset diimplementasikan • ____
- [ ] 5 varian state sesuai states.svg • ____

## Fungsional
- [ ] Tamu browse, cari, buka Detail tanpa login • ____
- [ ] Register/login/logout nyata; sesi pulih saat restart • ____
- [ ] 4 endpoint TVMaze (catalog, search, detail, episodes) via View->Controller->Repository->Remote->Dio • ____
- [ ] Debounce 350–500 ms; anti-stale; genre kompos; Hapus filter • ____
- [ ] Watchlist C/R(stream)/U/D; isolasi UID 2 akun • ____

## Guard & middleware
- [ ] AT-1 tap tab (requireAuth, tanpa middleware) • ____
- [ ] AT-2 simpan di Detail (requireAuth, tanpa middleware) • ____
- [ ] AT-3 guest direct /watchlist (AuthMiddleware nyata) • ____
- [ ] AT-4 authenticated direct /watchlist & /account -> berakhir di tab 1, bukan Home • ____

## Rules negatif
- [ ] field kurang/ekstra • status salah • note > 2000 • rating -1/11/non-numerik • ____
- [ ] showId != showDocId (create & update) ditolak • ____
- [ ] createdAt berubah / updatedAt bukan server time ditolak • ____

## Arsitektur & kualitas
- [ ] IndexedStack persisten; tanpa Get.offNamed antar tab; tanpa fenix untuk state • ____
- [ ] T-M13 scroll & query utuh setelah pindah tab dan back dari Detail • ____
- [ ] flutter analyze 0 issue; flutter test hijau • ____

## Git, rilis, submission
- [ ] 7 branch; commit deskriptif; main stabil • ____
- [ ] Nama NontonYuk; ikon original; INTERNET; 3 APK split-per-abi • ____
- [ ] Signing: demo boleh debug-signed; keystore produksi opsional untuk capstone • ____
- [ ] APK terinstal & alur inti jalan; laporan jujur fisik vs emulator • ____
- [ ] README + atribusi TVmaze (CC BY-SA) • ____
- [ ] 3 link publik terverifikasi incognito • ____
