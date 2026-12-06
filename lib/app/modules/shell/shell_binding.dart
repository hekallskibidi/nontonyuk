import 'package:get/get.dart';
import '../home/home_controller.dart';
import '../watchlist/watchlist_controller.dart';
import 'shell_controller.dart';

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    // Deterministik: hindari memakai instance lama yang sudah di-dispose saat alias route.
    _replace<ShellController>(() => ShellController());
    _replace<HomeController>(() => HomeController());
    _replace<WatchlistController>(() => WatchlistController());
  }

  void _replace<T>(T Function() builder) {
    if (Get.isRegistered<T>()) Get.delete<T>(force: true);
    Get.put<T>(builder());
  }
}
