import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/core/navigation/app_routes.dart';
import '../app_management/presentation/pages/app_locking_example.dart';
import '../authentication/services/auth_service.dart';

import '../usage_monitoring/controllers/usage_controller.dart';
import 'main_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      try {
        // Check if user is already logged in
        final authService = Get.find<AuthService>();
        if (authService.isLoggedIn) {
         // Get.put(UsageController());

          Get.offAllNamed(AppRoutes.mainPage);
        } else {
          // Check if there are existing users
          // final existingUsers = authService.getAllUsers();
          //  if (existingUsers.isNotEmpty) {
          Get.offAllNamed(AppRoutes.userSelection);
          // } else {
          //   Get.offAllNamed(AppRoutes.login);
          // }
        }
      } catch (e) {
        // If AuthService not found, navigate to login
        // Get.offAllNamed(AppRoutes.login);
        Get.offAllNamed(AppRoutes.userSelection);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            // colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            colors: [Color(0xFF667EEA), Color(0xFF5CC2F2)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.phone_android, size: 80, color: Colors.white),
              SizedBox(height: 24),
              Text(
                'InsightLock',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Digital Wellbeing',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
