# Matriks Ketertelusuran — NontonYuk v2.3.2
Bobot sesuai Official Assignment Brief. Status artefak kode tidak berarti pengujian sudah lulus; centang bukti hanya setelah uji aktual di mesin/perangkat.

## 1. Kriteria resmi
| Slot | Kriteria resmi | Bobot |
|---|---|---|
| R1 | Wireframe & Alur UI/UX | 10 |
| R2 | Struktur Kode & Arsitektur GetX MVVM | 15 |
| R3 | Login & Register | 15 |
| R4 | Home REST API & Search | 20 |
| R5 | Detail & AuthMiddleware | 15 |
| R6 | Catatan Akun Firestore & Logout | 15 |
| R7 | Build APK & Kebersihan Git Branching | 10 |
| — | Total wajib | 100 |
| B1 | Filter kategori | +5 |
| B2 | Hive CE Offline | +5 |
| B3 | Dark/Light Mode | +5 |
| — | Total maksimum | 115 |

## 2. Matriks
| ID | Requirement | Slot | Artefak/modul | Uji | Bukti | Status |
|---|---|---|---|---|---|---|
| W1 | Login validasi + Firebase + error Indonesia | R3 | modules/auth; auth_service | T-W1, T-M2 | test + screenshot | ☐ |
| W2 | Register konfirmasi + duplikat email | R3 | modules/auth | T-W2, T-M1 | test + console | ☐ |
| W3 | Struktur MVVM modular + DI | R2 | lib/app; bindings | flutter analyze | 0 issue + tree | ☐ |
| W4 | Home katalog real via repository + Dio | R4 | home; show_repository | T-U1/2, T-M4 | screenshot data real | ☐ |
| W5 | Search debounce, anti-stale, clear filter | R4 | home_controller | T-U5, T-W6, T-M6 | test + rekaman | ☐ |
| W6 | Detail poster 2:3 + episodes + sanitasi + null | R5 | detail; poster_image | T-U7, T-W8, T-M8 | screenshot | ☐ |
| W7 | Watchlist CRUD real-time per UID | R6 | watchlist; remote_data_source | T-M10 | rekaman CRUD | ☐ |
| W8 | AuthMiddleware route + guard internal + intent | R5 | auth_middleware; auth_service | AT-1..AT-4 | log + rekaman | ☐ |
| W9 | Akun: email, statistik nyata, logout | R6 | watchlist_view/controller | T-M3/10 | statistik cocok | ☐ |
| W10 | Loading/error/empty/success | R4 | state_views | T-W3/4/5/7 | screenshot states | ☐ |
| W11 | Null-safety field API | R4 | models; formatters | T-U1/2/3 | fixture hijau | ☐ |
| W12 | Rules owner-only + strict schema + rating 0..10 | R6 | firestore.rules | T-M10 negatif, T-U12 | permission-denied | ☐ |
| W13 | Git 7 branch, main stabil | R7 | repo | git log --graph | screenshot remote | ☐ |
| W14 | Build APK: nama, ikon, INTERNET, split-per-abi | R7 | android/; chore/release-apk | T-M12 | 3 APK + uji instal | ☐ |
| W15 | README + docs lengkap | R7 | README.md; docs/ | review | dokumen | ☐ |
| W16 | 3 link publik | R7 | repo/Pages/Releases | incognito | screenshot akses | ☐ |
| W17 | Identitas Neon Rush Full Dark, tombol solid, 2:3 | R1 | theme; widgets | checklist visual | screenshot 5 layar | ☐ |
| W18 | Katalog publik untuk tamu | R5 | shell; home; detail | T-M14 | rekaman guest | ☐ |
| W19 | State tab & scroll persisten (IndexedStack) | R2 | shell_controller | T-M13 | rekaman | ☐ |
| W20 | Wireframe 5 layar + states + diagram 8 alur + contact sheet | R1 | docs/wireframe/* | validasi XML + render | contact sheet lengkap | ☐ |
| W21 | Intent dikonsumsi saat SUDAH LOGIN (post-frame jika shell aktif; onReady saat shell baru) | R5 | auth_middleware; shell_controller | AT-4, T-U14 | log + rekaman | ☐ |
| W22 | showId string == showDocId; konversi int aman | R6 | watchlist_item; firestore.rules | T-U13, T-M10 | uji negatif ditolak | ☐ |
| B1 | Filter genre client-side dikombinasikan dengan query | R4 + bonus | home_controller; home_view | T-M7 | filter+query | ☐ |
| B2 | Hive CE offline (BELUM DIIMPLEMENTASIKAN) | bonus | — | T-M11 | mode pesawat | ☐ |
| B3 | Dark/Light mode persisten (BELUM DIIMPLEMENTASIKAN; saat ini Full Dark) | bonus | app_theme | T-M11 | restart persist | ☐ |

## 3. Rekap
R1: W17, W20 • R2: W3, W19 • R3: W1, W2 • R4: W4, W5, W10, W11 (+B1) •
R5: W6, W8, W18, W21 • R6: W7, W9, W12, W22 • R7: W13, W14, W15, W16.
Source Flutter untuk fitur utama sudah tersedia; status DONE tetap hanya bila bukti nyata terisi. Build/analyze/test belum diverifikasi di lingkungan ini.
