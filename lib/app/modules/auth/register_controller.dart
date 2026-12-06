import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import 'login_controller.dart';

class RegisterController extends GetxController {
  final auth = Get.find<AuthService>();
  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmC = TextEditingController();
  final isLoading = false.obs;
  final obscure = true.obs;
  final errorMessage = RxnString();

  Future<void> submit() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    final failure = await auth.register(emailC.text, passwordC.text);
    isLoading.value = false;
    if (failure != null) {
      errorMessage.value = failure.message;
      return;
    }
    LoginController.completeAuth();
  }

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    confirmC.dispose();
    super.onClose();
  }
}
