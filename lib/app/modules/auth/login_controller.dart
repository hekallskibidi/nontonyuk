import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../shell/shell_controller.dart';

class LoginController extends GetxController {
  final auth = Get.find<AuthService>();
  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final isLoading = false.obs;
  final obscure = true.obs;
  final errorMessage = RxnString();

  /// Login bisa menjadi root (cold-start deep link). Jangan panggil Get.back() membabi buta.
  void close() {
    auth.clearPending();
    if (Get.isRegistered<ShellController>()) {
      Get.back();
    } else {
      Get.offAllNamed(Routes.home);
    }
  }

  Future<void> submit() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    final failure = await auth.signIn(emailC.text, passwordC.text);
    isLoading.value = false;
    if (failure != null) {
      errorMessage.value = failure.message;
      return;
    }
    completeAuth();
  }

  /// Dipakai Login & Register. Tidak membangun ulang Home/Detail bila sudah ada di stack.
  static void completeAuth() {
    if (Get.isRegistered<ShellController>()) {
      Get.until((r) => r.settings.name != Routes.login && r.settings.name != Routes.register);
    } else {
      Get.offAllNamed(Routes.home);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<ShellController>()) {
        Get.find<ShellController>().consumePendingIntent();
      }
    });
  }

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    super.onClose();
  }
}
