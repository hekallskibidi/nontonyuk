import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../data/services/auth_service.dart';
import '../modules/shell/shell_controller.dart';
import 'app_routes.dart';

/// GetMiddleware HANYA berjalan pada navigasi route bernama (/watchlist, /account).
/// Tap tab internal dan tombol simpan memakai AuthService.requireAuth, bukan middleware.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    auth.setPending(RouteIntent(route ?? Routes.watchlist));

    if (!auth.isLoggedIn) return const RouteSettings(name: Routes.login);

    // Sudah login: onReady tidak dipanggil ulang bila controller lama masih hidup.
    if (Get.isRegistered<ShellController>()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.isRegistered<ShellController>()) {
          Get.find<ShellController>().consumePendingIntent();
        }
      });
    }
    return const RouteSettings(name: Routes.home);
  }
}
