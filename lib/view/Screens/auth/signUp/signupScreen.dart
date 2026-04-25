import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../controller/aut_Controller/auth_Controller.dart';
import '../../../component/customWegits/customButton/custombutton.dart';
import '../../../component/customWegits/custom_text_fields/custom_text_fields.dart';
import '../../../utils/constants/app_colors/App_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/helper_validators/validators/validators_screen.dart';


class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: controller.signupFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ).animate().fadeIn(),

                const SizedBox(height: 16),
                const Text(
                  'Create Account ✨',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),

                const SizedBox(height: 8),
                Text(
                  'Join ChatApp today',
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 40),

                CustomTextField(
                  controller: controller.emailController,
                  hintText: AppStrings.email,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

                const SizedBox(height: 16),

                Obx(() => CustomTextField(
                  controller: controller.passwordController,
                  hintText: AppStrings.password,
                  prefixIcon: Icons.lock_outline,
                  obscureText: !controller.isPasswordVisible.value,
                  validator: Validators.password,
                  suffix: IconButton(
                    icon: Icon(
                      controller.isPasswordVisible.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.primary,
                    ),
                    onPressed: controller.togglePasswordVisibility,
                  ),
                )).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

                const SizedBox(height: 32),

                Obx(() => CustomButton(
                  text: AppStrings.signup,
                  onPressed: controller.signup,
                  isLoading: controller.isLoading.value,
                )).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 24),

                Center(
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: RichText(
                      text: TextSpan(
                        text: AppStrings.alreadyHaveAccount,
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                        children: const [
                          TextSpan(
                            text: 'Login',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}