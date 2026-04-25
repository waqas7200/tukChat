import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Services/auth_service/auth_service.dart';
import '../../Services/profile_service/profile_service.dart';
import '../../Services/supabse_service/supabase_service.dart';
import '../../model/user_Model/user_Model.dart';


class SettingsController extends GetxController {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  final isDarkMode = false.obs;
  final notificationsEnabled = true.obs;
  final currentUser = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    _loadPreferences();
    _loadUser();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('darkMode') ?? false;
    notificationsEnabled.value = prefs.getBool('notifications') ?? true;
  }

  Future<void> _loadUser() async {
    final id = SupabaseService.currentUserId;
    if (id == null) return;
    currentUser.value = await _profileService.getProfile(id);
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
  }

  Future<void> toggleNotifications(bool value) async {
    notificationsEnabled.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
  }

  Future<void> logout() async {
    await _authService.signOut();
    Get.offAllNamed('/login');
  }
}