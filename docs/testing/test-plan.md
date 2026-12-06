# Rencana Pengujian — NontonYuk v2.3.2
Daftar berikut adalah target pengujian; jangan menandai lulus tanpa hasil aktual. Test yang tersedia dalam source saat ini: `validators_test.dart`, `html_sanitizer_test.dart`, `show_model_test.dart`, dan `watchlist_item_test.dart`.
Perintah: flutter analyze • flutter test • flutter test --coverage

## 1. Unit
T-U1 parse Show lengkap • T-U2 parse Show minimal/null • T-U3 unwrap search
T-U4 komposisi genre+query • T-U5 anti-stale • T-U6 mapping status enum
T-U7 sanitasi HTML • T-U8 preferensi tema (DEFERRED) • T-U9 fallback cache (DEFERRED) • T-U10 validator form
T-U11 serialisasi WatchlistItem: 11 field, null eksplisit, serverTimestamp
T-U12 rating: null diterima; -1/11/non-numerik ditolak
T-U13 showId round-trip: 123 (int) -> "123" (string) -> 123; string rusak -> int.tryParse null (tidak crash)
T-U14 intent idempoten: consumePendingIntent dipanggil dua kali hanya menerapkan satu aksi

## 2. Widget
T-W1 Login validasi + toggle + disable saat loading • T-W2 Register mismatch
T-W3 skeleton • T-W4 error + retry • T-W5 empty watchlist • T-W6 debounce satu panggilan
T-W7 empty search + Hapus filter • T-W8 missing poster rasio 2:3

## 3. Acceptance test guard & middleware
| ID | Langkah | Harapan | Bukti |
|---|---|---|---|
| AT-1 | Guest Home -> tap tab Watchlist -> login | requireAuth menahan tab (TANPA middleware); kembali ke shell; tab 1 terbuka; state Home utuh | rekaman + log route |
| AT-2 | Guest Detail -> tap Simpan -> login | requireAuth menahan write; kembali ke Detail sama; dokumen belum ada sampai simpan kedua | rekaman + Firestore |
| AT-3 | Guest -> Get.toNamed/offAllNamed '/watchlist' (atau initialRoute) | AuthMiddleware.redirect tercatat di log; pending RouteIntent; Login; completeAuth -> consumePendingIntent -> tab 1 | log middleware + rekaman |
| AT-4 | SUDAH LOGIN -> offAllNamed '/watchlist' dan '/account' | middleware menyimpan RouteIntent lalu redirect /home; bila shell aktif, konsumsi dijadwalkan post-frame; bila shell baru, onReady mengonsumsi intent; berakhir di tab 1 | log middleware/post-frame/onReady + rekaman dua route |

## 4. Manual/Integration
T-M1 register • T-M2 login salah/benar • T-M3 logout -> tab Home & guard aktif
T-M4 katalog real • T-M5 mode pesawat + retry • T-M6 ketik cepat tanpa burst
T-M7 query+genre + Hapus filter • T-M8 Detail null-field + episodes + rasio 2:3
T-M10 CRUD + isolasi 2 akun + uji rules negatif (field, status, note, rating, showId != docId,
createdAt berubah, updatedAt bukan server time)
T-M11 Hive offline + tema persist (DEFERRED) • T-M12 APK release instal • T-M13 preservasi state • T-M14 guest browse

## 5. Log hasil (docs/testing/RESULTS.md saat eksekusi)
| ID | Tanggal | Perangkat/OS | Hasil aktual | Bukti (path) | Status |
