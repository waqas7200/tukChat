import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../Services/profile_service/profile_service.dart';
import '../../Services/storage_service/storage_service.dart';
import '../../Services/supabse_service/supabase_service.dart';
import '../../model/user_Model/user_Model.dart';
import '../../view/utils/constants/app_exceptions/app_exceptions.dart';


class ProfileController extends GetxController {
  final ProfileService _profileService = ProfileService();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final selectedGender = ''.obs;
  final selectedDate = Rxn<DateTime>();
  final pickedImage = Rxn<File>();
  final currentUser = Rxn<UserModel>();
  String? userId; // Store the ID here

  final genders = ['Male', 'Female', 'Other'];

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    userId = SupabaseService.currentUserId;
    
    // Check if we have userId in arguments (passed from signup)
    if (userId == null && Get.arguments != null && Get.arguments['userId'] != null) {
      userId = Get.arguments['userId'];
    }

    if (userId == null) {
      _showError('Session expired. Please login again.');
      Get.offAllNamed('/login');
      return;
    }

    final user = await _profileService.getProfile(userId!);
    currentUser.value = user;
    if (user != null) {
      nameController.text = user.fullName ?? '';
      addressController.text = user.address ?? '';
      selectedGender.value = user.gender ?? '';
      selectedDate.value = user.dateOfBirth;
    }
  }

  Future<void> pickImage() async {
    final xFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (xFile != null) pickedImage.value = File(xFile.path);
  }

  void selectDate(DateTime date) => selectedDate.value = date;

  String get formattedDate => selectedDate.value != null
      ? DateFormat('dd MMM yyyy').format(selectedDate.value!)
      : 'Select Date of Birth';

  Future<void> saveProfile() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedGender.value.isEmpty) {
      Get.snackbar('Error', 'Please select gender');
      return;
    }
    if (selectedDate.value == null) {
      Get.snackbar('Error', 'Please select date of birth');
      return;
    }

    isLoading.value = true;
    try {
      // ✅ Use stored userId
      if (userId == null) {
        _showError('Session expired. Please login again.');
        Get.offAllNamed('/login');
        return;
      }

      // ✅ avatarUrl safely lo — currentUser null bhi ho sakta hai naye user ke liye
      String? avatarUrl = currentUser.value?.avatarUrl;

      if (pickedImage.value != null) {
        avatarUrl = await _storageService.uploadAvatar(userId!, pickedImage.value!);
      }

      final user = UserModel(
        id: userId!,
        fullName: nameController.text.trim(),
        address: addressController.text.trim(),
        gender: selectedGender.value,
        dateOfBirth: selectedDate.value,
        avatarUrl: avatarUrl,
      );

      await _profileService.updateProfile(user);
      currentUser.value = user;
      Get.offAllNamed('/home');
    } on AppException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(ExceptionHandler.handle(e).message);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    super.onClose();
  }
  void _showError(String message) {        // ✅ Yahan bhi add karo
    Get.snackbar('Error', message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.85),
      colorText: Colors.white,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

}