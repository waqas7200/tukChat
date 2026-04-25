
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Services/auth_service/auth_service.dart';
import '../../Services/profile_service/profile_service.dart';
import '../../view/utils/constants/app_exceptions/app_exceptions.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.85),
      colorText: Colors.white,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final response = await _authService.signIn(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (response.user != null) {
        final isComplete =
            await _profileService.isProfileComplete(response.user!.id);
        if (isComplete) {
          Get.offAllNamed('/home');
        } else {
          Get.offAllNamed('/profile-setup');
        }
      }
    } on AppException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(ExceptionHandler.handle(e).message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup() async {
    if (!signupFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final response = await _authService.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      
      if (response.user != null) {
        // If session is null, it means email confirmation is required.
        // But for development, we assume it might be auto-confirmed or we still go to profile setup.
        // We can pass the userId as an argument to /profile-setup just in case.
        Get.offAllNamed('/profile-setup', arguments: {'userId': response.user!.id});
      }
    } on AppException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(ExceptionHandler.handle(e).message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _authService.signOut();
      Get.offAllNamed('/login');
    } on AppException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(ExceptionHandler.handle(e).message);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}