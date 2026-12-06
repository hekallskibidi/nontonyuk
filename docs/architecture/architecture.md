# Arsitektur Teknis — NontonYuk v2.3.2
Status: sumber Flutter sudah terintegrasi. Build, analyze, dan pengujian runtime masih menunggu konfigurasi lokal Flutter/Firebase.

## 1. Prinsip
GetX MVVM modular: View (Obx) -> Controller -> Repository -> RemoteDataSource/Service -> Dio/Firebase.
Tanpa setState untuk state bisnis. DI via Binding. Route bernama. 5 layar, 2 tab, satu shell.

## 2. Struktur folder
```text
lib/
├── main.dart                  # ensureInitialized -> Firebase.initializeApp -> runApp
├── firebase_options.dart      # dibuat di mesin lokal dengan flutterfire configure; tidak disertakan
└── app/
    ├── core/
    │   ├── constants/         # api_constants
    │   ├── theme/             # app_colors, app_theme
    │   ├── network/dio_client.dart
    │   ├── utils/             # validators, html_sanitizer
    │   ├── widgets/           # poster_image (2:3), state_views, primary_button (solid)
    │   └── errors/            # failures, error_mapper
    ├── data/
    │   ├── models/            # show_model, episode_model, search_result_model,
    │   │                      # watchlist_item (showId String)
    │   ├── remote/            # show_remote_data_source, watchlist_remote_data_source
    │   ├── repositories/      # show_repository, watchlist_repository
    │   └── services/          # auth_service (+pending intent)
    ├── modules/
    │   ├── shell/             # shell_controller, shell_binding, shell_view, bottom_nav
    │   ├── auth/              # login & register (completeAuth)
    │   ├── home/              # home_controller (katalog+query+genre+rating)
    │   ├── detail/            # detail_binding, detail_controller, detail_view
    │   └── watchlist/         # watchlist_binding, watchlist_controller (CRUD+statistik+akun), watchlist_view
    └── routes/                # app_routes, app_pages, auth_middleware
```

## 3. Shell & preservasi state
- /home = Obx(IndexedStack(index: shell.currentIndex, children: [HomeTab, WatchlistTab])).
- Kedua tab tetap mounted -> State & ScrollPosition bertahan saat pindah tab.
- Perpindahan tab memakai IndexedStack dan tidak membangun ulang controller. ShellBinding mendaftarkan Shell, Home, dan WatchlistController saat route shell dibuat; alias route langsung adalah jalur khusus dan dapat membuat ulang shell.
- fenix TIDAK dipakai untuk preservasi (fenix = recreate setelah dispose).
- Detail = Get.toNamed di atas shell; Get.back() hanya pop Detail.
- WatchlistController: stream user null -> idle; ada user -> stream Firestore UID;
  logout/ganti akun -> cancel stream + kosongkan statistik.

## 4. Pending intent (dua konsumen, idempoten)
```dart
// AuthService
PendingIntent? takePending() { final p = _pending; _pending = null; return p; }

// ShellController
@override
void onReady() {
  super.onReady();
  consumePendingIntent(); // kasus SUDAH LOGIN: completeAuth tidak pernah jalan
}

void consumePendingIntent() {
  final intent = auth.takePending(); // atomik: ambil & hapus, aman dipanggil dua kali
  if (intent is TabIntent) { currentIndex.value = intent.index; return; }
  if (intent is RouteIntent) {
    switch (intent.name) {
      case Routes.watchlist:
      case Routes.account: selectTab(1); break;
      default: currentIndex.value = 0;
    }
  }
  // SaveIntent: tidak ada auto-write; Detail sudah tampil, user menekan simpan lagi.
}
```
`completeAuth()` (Login/Register) menutup layer auth lalu memanggil `consumePendingIntent()`
pada ShellController yang sudah aktif. Karena `takePending()` mengosongkan intent,
pemanggilan ganda (onReady + completeAuth) tidak menghasilkan aksi ganda.

## 5. Konvensi state & pencarian
isLoading = false.obs; failure = Rxn<Failure>(); items = <T>[].obs.
View: Obx -> skeleton / ErrorView("Coba lagi") / EmptyView / konten.
Debounce 400 ms + CancelToken + sequence-id anti-stale; genre client-side kompos query.
Home: "Jelajahi serial" (urutan API) + "Rating tertinggi — dari katalog yang dimuat"
(sort rating.average desc, null terakhir, hanya page 0). Featured = item pertama dgn image & rating.

## 6. Identitas show (TVMaze int -> Firestore string)
```dart
// TVMaze memberi id int; Firestore memakai docId string.
final showId = show.id.toString();          // tulis
int? get tvmazeId => int.tryParse(showId);  // baca; null = data rusak, skip + log
```
docId = showId (string). Rules menegakkan `request.resource.data.showId == showDocId`.
Jangan pernah memakai operator ! pada hasil parse.

## 7. Dependensi (versi di-resolve di mesin)
get, dio, firebase_core, firebase_auth, cloud_firestore, cached_network_image,
html, google_fonts, url_launcher; dev: flutter_launcher_icons, flutter_lints, flutter_test.
Hive CE dan SharedPreferences belum digunakan pada implementasi ini (bonus ditunda).

## 8. Error mapping (Bahasa Indonesia)
Dio connection/timeout -> "Koneksi internet bermasalah. Periksa jaringanmu, lalu coba lagi."
404 -> "Data tidak ditemukan." | 429 -> backoff ±2 dtk retry 1x | 5xx -> "Server sedang bermasalah."
Parse -> "Data tidak dapat dibaca. Coba lagi." | FirebaseAuth per kode |
Firestore permission-denied -> "Akses ditolak. Pastikan kamu sudah masuk."

## 9. Keputusan visual
Tombol primary solid #FF4D6D + teks #121218 (5.81:1; putih di atas pink 3.21:1 gagal AA).
Gradient hanya play mark. Poster AspectRatio 2/3 + BoxFit.cover + fallback branded.
Statistik hanya dari Firestore; label: Total / Sedang ditonton / Selesai.
Atribusi TVmaze (CC BY-SA) ditampilkan pada Home dan Watchlist/Account + README. User-Agent Dio: NontonYuk/1.0.

## 10. Gerbang kualitas per merge
flutter analyze 0 issue • flutter test hijau (log nyata) • uji manual • commit deskriptif •
merge --no-ff • push terverifikasi.
