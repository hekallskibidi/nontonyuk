import 'package:get/get.dart';
import '../modules/auth/auth_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_view.dart';
import '../modules/detail/detail_binding.dart';
import '../modules/detail/detail_view.dart';
import '../modules/shell/shell_binding.dart';
import '../modules/shell/shell_view.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: Routes.login, page: () => const LoginView(), binding: AuthBinding()),
    GetPage(name: Routes.register, page: () => const RegisterView(), binding: AuthBinding()),
    GetPage(name: Routes.home, page: () => const ShellView(), binding: ShellBinding()),
    GetPage(name: Routes.detail, page: () => const DetailView(), binding: DetailBinding()),
    GetPage(
      name: Routes.watchlist,
      page: () => const ShellView(),
      binding: ShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.account,
      page: () => const ShellView(),
      binding: ShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
