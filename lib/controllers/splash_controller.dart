import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Screens
import '../screens/InitialLanguageScreen.dart';
import '../screens/OnboardingScreen.dart';
import '../screens/SimplifiedHomeScreen.dart'; // Contains TranslateHomePage

class SplashController extends GetxController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;
  var progress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    // 3 Second Loading Animation
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addListener(() {
      progress.value = animationController.value;
    });

    animationController.forward().then((_) => _navigate());
  }

  Future<void> _navigate() async {
    final prefs = await SharedPreferences.getInstance();

    // Check flags
    final hasCompletedSetup = prefs.getBool('hasCompletedSetup') ?? false;
    final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

    // Navigation Logic
    if (hasCompletedSetup) {
      if (hasSeenOnboarding) {
        // Go to Home
        Get.offAll(() => const TranslateHomePage());
      } else {
        // Go to Onboarding (if setup done but onboarding skipped/reset)
        Get.offAll(() => const OnboardingScreen());
      }
    } else {
      // First time user -> Language Selection
      Get.offAll(() => const InitialLanguageScreen());
    }
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}