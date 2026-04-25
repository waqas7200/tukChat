import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tuckchat/view/Screens/auth/login/loginScreen.dart';
import 'package:tuckchat/view/Screens/auth/signUp/signupScreen.dart';
import 'package:tuckchat/view/Screens/chhatScreen/chatScreenn.dart';
import 'package:tuckchat/view/Screens/profileScreen/profile_Set_up_screen.dart';
import 'package:tuckchat/view/Screens/splashScreen/splashhScreen.dart';
import 'package:tuckchat/view/component/customWegits/botttom_nav_bar/bottom_navigation_bar.dart';
import 'package:tuckchat/view/utils/theme/app_theme_app_theme.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
         url: 'https://jnuensggiamnecbusxhl.supabase.co',
         anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpudWVuc2dnaWFtbmVjYnVzeGhsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY5OTUyODMsImV4cCI6MjA5MjU3MTI4M30.v2uqGf0i1S0KDmIploCDuZLVHqHCU1sK9Z73Aaf_mBk',
  );
  // await Supabase.initialize(
  //   url: 'YOUR_SUPABASE_URL',        // Yahan apni URL lagao
  //   anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpudWVuc2dnaWFtbmVjYnVzeGhsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY5OTUyODMsImV4cCI6MjA5MjU3MTI4M30.v2uqGf0i1S0KDmIploCDuZLVHqHCU1sK9Z73Aaf_mBk', // Yahan apni key lagao
  // );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TukChat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/signup', page: () => const SignupScreen()),
        GetPage(name: '/profile-setup', page: () => const ProfileSetupScreen()),
        GetPage(name: '/home', page: () => const MainScreen()),
        GetPage(name: '/chat', page: () => const ChatScreen()),
      ],
    );
  }
}