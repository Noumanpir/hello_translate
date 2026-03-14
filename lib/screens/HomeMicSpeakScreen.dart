import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:permission_handler/permission_handler.dart';

import '../controllers/mic_controller.dart';

// Screens for navigation
import 'SimplifiedHomeScreen.dart';
import 'conversation_screen.dart'; // LanguageSwitcherPage
import 'voice_notes_screen.dart'; // SpeakNameScreen
import 'camera-ui.dart';

class HomeMicSpeakScreen extends StatelessWidget {
  final String sourceLanguage;
  final String targetLanguage;

  const HomeMicSpeakScreen({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final MicController controller = Get.put(MicController());

    // Initialize Logic
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseAnalytics.instance.logScreenView(screenName: 'HomeMicSpeakScreen');
      controller.initializeSpeech(sourceLanguage);
    });

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final backgroundColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Voice Input'.tr()),
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: blueColor),
          onPressed: controller.navigateBackWithResult,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Obx(() => Text(
                    controller.transcribedText.value.isEmpty
                        ? 'Speak now...'.tr()
                        : controller.transcribedText.value,
                    style: TextStyle(
                      color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      fontFamily: 'NotoSans',
                    ),
                  )),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => Material(
                color: controller.isListening.value ? Colors.red : blueColor,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: const Color.fromRGBO(0, 0, 0, 0.3),
                child: IconButton(
                  icon: Icon(
                    controller.isListening.value ? Icons.mic_off : Icons.mic,
                    color: Colors.white,
                    size: 32,
                  ),
                  onPressed: controller.isListening.value
                      ? controller.stopListening
                      : () => controller.startListening(sourceLanguage),
                  tooltip: controller.isListening.value
                      ? 'Stop Listening'.tr()
                      : 'Start Listening'.tr(),
                ),
              )),
              Obx(() {
                if (controller.isListening.value) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: CircularProgressIndicator(),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, controller),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, MicController controller) {
    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[300]!, width: 1),
        ),
        color: theme.scaffoldBackgroundColor,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Home
          IconButton(
            icon: Icon(Icons.home, color: textColor, size: 28),
            onPressed: () {
              controller.showAds(() {
                FirebaseAnalytics.instance.logEvent(
                  name: 'select_content',
                  parameters: {'content_type': 'nav_icon', 'item_id': 'home'},
                );
                Get.offAll(() => const TranslateHomePage());
              });
            },
            tooltip: 'Home'.tr(),
          ),

          // Camera - Uses strict logic in controller (Permission -> Ad -> Navigate)
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: textColor, size: 28),
            onPressed: () async {
              // Replicating original logic: Check permission -> Get cameras -> Show Ad -> Navigate
              if (await Permission.camera.request().isGranted) {
                try {
                  final cameras = await availableCameras();
                  controller.showAds(() {
                    FirebaseAnalytics.instance.logEvent(
                      name: 'select_content',
                      parameters: {'content_type': 'nav_icon', 'item_id': 'camera'},
                    );
                    Get.offAll(() => CameraUIScreen(cameras: cameras));
                  });
                } catch (e) {
                  debugPrint('Camera error: $e');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('CameraError'.tr())),
                    );
                  }
                }
              } else {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('CameraPermissionDenied'.tr()),
                        action: SnackBarAction(
                          label: 'openSettings'.tr(),
                          onPressed: () => openAppSettings(),
                        )
                    ),
                  );
                }
              }
            },
            tooltip: 'Camera'.tr(),
          ),

          // Users
          IconButton(
            icon: Icon(Icons.people_alt_outlined, color: textColor, size: 28),
            onPressed: () {
              controller.showAds(() {
                FirebaseAnalytics.instance.logEvent(
                  name: 'select_content',
                  parameters: {'content_type': 'nav_icon', 'item_id': 'face_to_face'},
                );
                Get.offAll(() => const LanguageSwitcherPage());
              });
            },
            tooltip: 'Users'.tr(),
          ),

          // Edit
          IconButton(
            icon: Icon(Icons.edit_outlined, color: blueColor, size: 28),
            onPressed: () {
              controller.showAds(() {
                FirebaseAnalytics.instance.logEvent(
                  name: 'select_content',
                  parameters: {'content_type': 'nav_icon', 'item_id': 'speak'},
                );
                Get.offAll(() => const SpeakNameScreen());
              });
            },
            tooltip: 'Edit'.tr(),
          ),
        ],
      ),
    );
  }
}