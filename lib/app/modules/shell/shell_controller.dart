import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';

class ShellController extends GetxController {
  final auth = Get.find<AuthService>();
  final currentIndex = 0.obs;
  Worker? _authWorker;

  @override
  void onInit() {
    super.onInit();
    _authWorker = ever<User?>(auth.user, (u) {
      if (u == null && currentIndex.value != 0) currentIndex.value = 0;
    });
  }

  @override
  void onReady() {
    super.onReady();
    consumePendingIntent();
  }

  void requestTab(int index) {
    if (index == 1 && !auth.requireAuth(TabIntent(1))) return;
    currentIndex.value = index;
  }

  /// Idempoten: takePending mengosongkan intent, aman dipanggil dari onReady & completeAuth.
  void consumePendingIntent() {
    final p = auth.takePending();
    if (p is TabIntent) {
      currentIndex.value = p.index;
    } else if (p is RouteIntent) {
      currentIndex.value = (p.name == Routes.watchlist || p.name == Routes.account) ? 1 : 0;
    } else if (p is SaveIntent) {
      // Tidak ada auto-write. Detail sudah tampil; user menekan tombol simpan lagi.
      Get.snackbar('Berhasil masuk', 'Tekan "Tambahkan ke Watchlist" sekali lagi untuk menyimpan.',
          snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 3));
    }
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }
}
