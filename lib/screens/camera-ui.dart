import 'package:camera/camera.dart' hide CameraController;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../controllers/camera_controller.dart';
import '../widgets/CommonAppBar.dart';

import 'SimplifiedHomeScreen.dart';
import 'conversation_screen.dart'; 
import 'voice_notes_screen.dart'; 
import 'image-ocr.dart';

class CameraUIScreen extends StatelessWidget {
  final List<CameraDescription> cameras;

  const CameraUIScreen({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final CameraController controller = Get.put(CameraController());

    // Initialize Camera logic
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseAnalytics.instance.logScreenView(screenName: 'CameraUIScreen');
      controller.initCamera(cameras);
    });

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    // ERROR STATE: No Cameras
    if (cameras.isEmpty) {
      return Scaffold(
        appBar: CommonAppBar(
          sourceLanguage: 'English',
          targetLanguage: 'Spanish',
          onSwapPressed: () {},
          onSourceLanguageChanged: (val) {},
          onTargetLanguageChanged: (val) {},
        ),
        body: Center(
          child: Text(
            'noCamerasAvailable'.tr(),
            style: TextStyle(color: textColor, fontFamily: 'NotoSansArabic'),
          ),
        ),
        bottomNavigationBar: _buildBottomNavigationBar(context, controller),
      );
    }

    // MAIN STATE
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => CommonAppBar(
          sourceLanguage: controller.selectedSourceLanguage.value,
          targetLanguage: controller.selectedTargetLanguage.value,
          onSwapPressed: controller.swapLanguages,
          onSourceLanguageChanged: (val) {
            if (val != null) controller.updateSourceLanguage(val);
          },
          onTargetLanguageChanged: (val) {
            if (val != null) controller.updateTargetLanguage(val);
          },
        )),
      ),
      body: Obx(() {
        // Show loading if camera isn't ready
        if (!controller.isCameraInitialized.value || controller.cameraController == null) {
          return Center(child: CircularProgressIndicator(color: blueColor));
        }

        final camera = controller.cameraController!;
        final mediaSize = MediaQuery.of(context).size;
        // Calculate scale to fill screen
        final scale = 1 / (camera.value.aspectRatio * mediaSize.aspectRatio);

        return Stack(
          children: [
            // Camera Preview
            Positioned.fill(
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.topCenter,
                child: CameraPreview(camera),
              ),
            ),

            // Bottom Action Bar (Overlay)
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.scaffoldBackgroundColor,
                          Color.fromRGBO(theme.scaffoldBackgroundColor.red, theme.scaffoldBackgroundColor.green, theme.scaffoldBackgroundColor.blue, 0),
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Insert Image Button (Triggers Ad -> ImageOcr)
                        _circleIconButton(
                          context,
                          Icons.photo_library_outlined,
                              () => controller.pickImageFromGalleryAndNavigate(),
                          'Insert image'.tr(),
                        ),

                        // Capture Button (Triggers Ad -> CameraOcr)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: isDarkTheme ? Colors.white : Colors.black,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: isDarkTheme ? const Color.fromRGBO(0, 0, 0, 0.6) : const Color.fromRGBO(158, 158, 158, 0.6),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: GestureDetector(
                              onTap: controller.takePicture,
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDarkTheme ? Colors.black : Colors.white,
                                    width: 4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Flash Toggle
                        Obx(() => _circleIconButton(
                          context,
                          // Use package enum 'FlashMode' via controller state
                          controller.flashMode.value.toString().contains('torch') // Simple check or import Camera package
                              ? Icons.flashlight_on_outlined
                              : Icons.flashlight_off_outlined,
                          controller.toggleFlash,
                          'Toggle flash'.tr(),
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
      bottomNavigationBar: _buildBottomNavigationBar(context, controller),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, CameraController controller) {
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
          // Home Button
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

          // Camera Button (Active)
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: blueColor, size: 28),
            onPressed: () {
              FirebaseAnalytics.instance.logEvent(
                name: 'select_content',
                parameters: {'content_type': 'nav_icon', 'item_id': 'camera'},
              );
            },
            tooltip: 'Camera'.tr(),
          ),

          // Users Button
          IconButton(
            icon: Icon(Icons.people_alt_outlined, color: textColor, size: 28),
            onPressed: () {
              controller.showAds(() {
                FirebaseAnalytics.instance.logEvent(
                  name: 'select_content',
                  parameters: {'content_type': 'nav_icon', 'item_id': 'face_to_face'},
                );
                // Ensure class name matches your file
                Get.offAll(() => const LanguageSwitcherPage());
              });
            },
            tooltip: 'Users'.tr(),
          ),

          // Edit Button
          IconButton(
            icon: Icon(Icons.edit_outlined, color: textColor, size: 28),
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

  Widget _circleIconButton(BuildContext context, IconData icon, VoidCallback onPressed, String tooltip) {
    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    return Material(
      color: isDarkTheme ? const Color(0xFF2E2E2E) : Colors.grey[200],
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: const Color.fromRGBO(0, 0, 0, 0.3),
      child: IconButton(
        icon: Icon(icon, color: theme.textTheme.bodyLarge?.color, size: 24),
        onPressed: onPressed,
        splashRadius: 20,
        tooltip: tooltip,
      ),
    );
  }
}