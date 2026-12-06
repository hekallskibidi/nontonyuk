# Alur Navigasi & Autentikasi — NontonYuk v2.3.2
Diagram: docs/wireframe/navigation-flow.svg (8 baris skenario).

## 1. Startup
WidgetsFlutterBinding.ensureInitialized() -> await Firebase.initializeApp(options) -> runApp -> InitialBinding -> initialRoute /home (katalog publik). Firebase harus selesai diinisialisasi sebelum runApp.
Sesi dipulihkan otomatis; UI bereaksi via stream user.

## 2. Route
| Route | Fisik | Middleware | Cara panggil |
|---|---|---|---|
| /login | Login | — | Get.toNamed (di atas layar asal) |
| /register | Register | — | Get.toNamed dari Login |
| /home | Shell IndexedStack 2 tab | — | initialRoute / offAllNamed |
| /detail | Detail | — | Get.toNamed(arguments id/model) |
| /watchlist | alias -> /home tab 1 | AuthMiddleware | offAllNamed / initialRoute |
| /account | alias -> /home tab 1 | AuthMiddleware | offAllNamed / initialRoute |
/watchlist dan /account adalah alias route yang dijaga AuthMiddleware; navigasi tab normal tetap internal.
Navigasi internal antar tab TIDAK memakai route; cukup shell.requestTab(i).

## 3. Batas middleware (tegas)
GetMiddleware hanya berjalan saat GetX menavigasi ke GetPage terkait.
Tap tab internal (IndexedStack) dan tombol Simpan di Detail TIDAK menghasilkan navigasi route,
sehingga TIDAK melewati middleware; keduanya memakai AuthService.requireAuth.

## 4. AuthMiddleware untuk DUA keadaan
```dart
@override
RouteSettings? redirect(String? route) {
  final auth = Get.find<AuthService>();
  auth.setPending(RouteIntent(route));            // disimpan untuk kedua keadaan
  if (!auth.isLoggedIn) {
    return const RouteSettings(name: Routes.login); // guest -> login
  }
  // Jika shell sudah aktif, middleware menjadwalkan consumePendingIntent post-frame.
  // Pada cold start, ShellController.onReady mengonsumsi intent.
  return const RouteSettings(name: Routes.home);
}
```
- Guest: Login sukses -> completeAuth -> consumePendingIntent -> tab tujuan.
- Sudah login: completeAuth TIDAK berjalan. Intent dikonsumsi ShellController.onReady()
  setelah ShellBinding aktif -> tab tujuan. Pengguna tidak boleh tertinggal di tab Home.

## 5. completeAuth (Login & Register)
```dart
final auth = Get.find<AuthService>();
if (Get.isRegistered<ShellController>()) {
  Get.until((r) => r.settings.name != Routes.login && r.settings.name != Routes.register);
} else {
  Get.offAllNamed(Routes.home); // cold-start deep link: belum ada shell
}
WidgetsBinding.instance.addPostFrameCallback((_) {
  Get.find<ShellController>().consumePendingIntent(); // idempoten
});
```

## 6. Guard internal
```dart
bool requireAuth(PendingIntent intent) {
  if (isLoggedIn) return true;
  setPending(intent);
  Get.toNamed(Routes.login);
  return false;
}
```
Tab: shell.requestTab(1) -> requireAuth(TabIntent(1)).
Simpan: DetailController.save() -> requireAuth(SaveIntent(showId)).

## 7. Logout
Konfirmasi -> signOut -> cancel stream + reset statistik -> auth stream mengembalikan currentIndex ke 0 dan membatalkan stream Watchlist -> snackbar.
Shell tetap publik; tab 1 kembali ter-guard.

## 8. Acceptance test terkait
AT-1 tap tab (internal) • AT-2 simpan di Detail (internal) •
AT-3 guest direct route /watchlist (middleware) • AT-4 authenticated direct route /watchlist & /account
(middleware + onReady). Lihat docs/testing/test-plan.md.
