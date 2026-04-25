import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../controller/profile_Controller/profile-Controller.dart';
import '../../component/customWegits/customButton/custombutton.dart';
import '../../component/customWegits/custom_text_fields/custom_text_fields.dart';
import '../../utils/constants/app_colors/App_colors.dart';
import '../../utils/constants/app_strings/app_strings.dart';
import '../../utils/helper_validators/validators/validators_screen.dart';


class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                const SizedBox(height: 24),
                Text(
                  AppStrings.completeProfile,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ).animate().fadeIn().slideY(begin: -0.1),

                const SizedBox(height: 8),
                Text(
                  'Tell us about yourself',
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 32),

                // Avatar picker
                Obx(() => GestureDetector(
                  onTap: controller.pickImage,
                  child: Stack(
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryLight],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: controller.pickedImage.value != null
                              ? Image.file(controller.pickedImage.value!, fit: BoxFit.cover)
                              : const Icon(Icons.person, color: Colors.white, size: 50),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                )).animate().scale(duration: 500.ms, curve: Curves.elasticOut),

                const SizedBox(height: 32),

                CustomTextField(
                  controller: controller.nameController,
                  hintText: AppStrings.fullName,
                  prefixIcon: Icons.person_outline,
                  validator: (v) => Validators.required(v, 'Name'),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

                const SizedBox(height: 16),

                CustomTextField(
                  controller: controller.addressController,
                  hintText: AppStrings.address,
                  prefixIcon: Icons.location_on_outlined,
                  validator: (v) => Validators.required(v, 'Address'),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

                const SizedBox(height: 16),

                // Gender dropdown
                Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(16),
                    color: isDark ? AppColors.surfaceDark : AppColors.bgLight,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.selectedGender.value.isEmpty
                          ? null
                          : controller.selectedGender.value,
                      hint: Row(
                        children: const [
                          Icon(Icons.people_outline, color: AppColors.primary),
                          SizedBox(width: 12),
                          Text('Select Gender'),
                        ],
                      ),
                      isExpanded: true,
                      items: controller.genders
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (v) => controller.selectedGender.value = v!,
                    ),
                  ),
                )).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),

                const SizedBox(height: 16),

                // Date of Birth
                Obx(() => GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2000),
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                      builder: (context, child) => Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(primary: AppColors.primary),
                        ),
                        child: child!,
                      ),
                    );
                    if (date != null) controller.selectDate(date);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(16),
                      color: isDark ? AppColors.surfaceDark : AppColors.bgLight,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cake_outlined, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Text(
                          controller.formattedDate,
                          style: TextStyle(
                            color: controller.selectedDate.value != null
                                ? (isDark ? Colors.white : Colors.black)
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                )).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1),

                const SizedBox(height: 32),

                Obx(() => CustomButton(
                  text: AppStrings.saveProfile,
                  onPressed: controller.saveProfile,
                  isLoading: controller.isLoading.value,
                )).animate().fadeIn(delay: 800.ms),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}