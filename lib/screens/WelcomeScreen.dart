import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'OnboardingScreen.dart';
import 'SimplifiedHomeScreen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<bool> _hasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasSeen = prefs.getBool('hasSeenOnboarding') ?? false;
      debugPrint('hasSeenOnboarding read: $hasSeen');
      return hasSeen;
    } catch (e) {
      debugPrint('Error reading hasSeenOnboarding: $e');
      return false;
    }
  }

  Future<void> _markSetupCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasCompletedSetup', true);
      debugPrint('Setup marked as completed');
    } catch (e) {
      debugPrint('Error saving hasCompletedSetup: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    FirebaseAnalytics.instance.logScreenView(screenName: 'WelcomeScreen');
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/welcome_background.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 170),
                      Text(
                        'Welcome to Hello Translates'.tr(),
                        style: TextStyle(
                          fontSize: screenWidth * 0.07,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'NotoSans',
                          color: const Color(0xFF0A6EFF),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Your journey to seamless translation starts here!'.tr(),
                        style: TextStyle(
                          fontSize: screenWidth * 0.045,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'NotoSans',
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: ElevatedButton(
                    onPressed: () async {
                      await _markSetupCompleted();
                      final hasSeenOnboarding = await _hasSeenOnboarding();
                      debugPrint('Navigating from WelcomeScreen, hasSeenOnboarding: $hasSeenOnboarding');

                      // GetX Navigation
                      if (hasSeenOnboarding) {
                        Get.off(() => const TranslateHomePage());
                      } else {
                        Get.off(() => const OnboardingScreen());
                      }

                      FirebaseAnalytics.instance.logEvent(name: 'welcome_continue_clicked');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A6EFF),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(
                      'Continue'.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'NotoSans',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}