import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/primary_button.dart';
import '../../routes/app_routes.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
          onPressed: controller.close,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                          colors: [AppColors.hotPink, AppColors.electricPurple]),
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                      children: [
                        TextSpan(text: 'Nonton', style: TextStyle(color: AppColors.textPrimary)),
                        TextSpan(text: 'Yuk', style: TextStyle(color: AppColors.electricPurple)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Cerita favoritmu\ndimulai dari sini.',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 28),
                const Text('Email', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.emailC,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  decoration: const InputDecoration(hintText: 'name@email.com'),
                ),
                const SizedBox(height: 16),
                const Text('Password', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 6),
                Obx(() => TextFormField(
                      controller: controller.passwordC,
                      obscureText: controller.obscure.value,
                      validator: Validators.password,
                      decoration: InputDecoration(
                        hintText: 'Minimal 6 karakter',
                        suffixIcon: IconButton(
                          tooltip: 'Tampilkan password',
                          icon: Icon(controller.obscure.value ? Icons.visibility_off : Icons.visibility,
                              size: 18, color: AppColors.textMuted),
                          onPressed: () => controller.obscure.toggle(),
                        ),
                      ),
                    )),
                const SizedBox(height: 12),
                Obx(() => controller.errorMessage.value == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(controller.errorMessage.value!,
                            style: const TextStyle(color: AppColors.error, fontSize: 12)),
                      )),
                Obx(() => PrimaryButton(
                      label: 'Masuk',
                      loading: controller.isLoading.value,
                      onPressed: controller.submit,
                    )),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: () => Get.toNamed(Routes.register),
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 13),
                        children: [
                          TextSpan(text: 'Belum punya akun? ', style: TextStyle(color: AppColors.textMuted)),
                          TextSpan(text: 'Daftar',
                              style: TextStyle(color: AppColors.hotPink, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text('Tutup untuk kembali ke katalog tanpa akun.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
