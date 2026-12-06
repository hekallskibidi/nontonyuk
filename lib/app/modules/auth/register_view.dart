import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/primary_button.dart';
import 'register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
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
                Text('Buat akun baru',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                const Center(
                  child: Text('Simpan serial dan catatanmu.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ),
                const SizedBox(height: 24),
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
                const SizedBox(height: 16),
                const Text('Konfirmasi password', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 6),
                Obx(() => TextFormField(
                      controller: controller.confirmC,
                      obscureText: controller.obscure.value,
                      validator: (v) => Validators.confirm(v, controller.passwordC.text),
                      decoration: InputDecoration(
                        hintText: 'Ulangi password',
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
                    : Text(controller.errorMessage.value!,
                        style: const TextStyle(color: AppColors.error, fontSize: 12))),
                const SizedBox(height: 12),
                Obx(() => PrimaryButton(
                      label: 'Buat Akun',
                      loading: controller.isLoading.value,
                      onPressed: controller.submit,
                    )),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 13),
                        children: [
                          TextSpan(text: 'Sudah punya akun? ', style: TextStyle(color: AppColors.textMuted)),
                          TextSpan(text: 'Masuk', style: TextStyle(color: AppColors.hotPink, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
