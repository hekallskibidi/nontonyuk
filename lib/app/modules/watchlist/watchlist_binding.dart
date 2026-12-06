import 'package:get/get.dart';
import 'watchlist_controller.dart';

/// Dipakai bila Watchlist dibuka sebagai route mandiri.
/// Pada shell, controller sudah didaftarkan ShellBinding karena IndexedStack membangun kedua tab.
class WatchlistBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<WatchlistController>()) {
      Get.put<WatchlistController>(WatchlistController());
    }
  }
}
