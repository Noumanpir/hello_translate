import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:permission_handler/permission_handler.dart';

import '../controllers/voice_controller.dart';
import 'SimplifiedHomeScreen.dart';
import 'settings_drawer.dart';
import 'voice_notes_screen.dart';
import 'camera-ui.dart';

class LanguageSwitcherPage extends StatelessWidget {
  const LanguageSwitcherPage({super.key});

  static const blueColor = Color(0xFF4A90E2);

  @override
  Widget build(BuildContext context) {
    final VoiceController controller = Get.put(VoiceController());

    FirebaseAnalytics.instance.logScreenView(screenName: 'LanguageSwitcherPage');

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final cardColor = isDarkTheme ? const Color(0xFF2E2E2E) : Colors.grey[300]!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // -------------------------
                // SPEAKER 1 (Top)
                // -------------------------
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          // Translated Text
                          Positioned(
                            top: 80, left: 16, right: 16, bottom: 16,
                            child: SingleChildScrollView(
                              child: Obx(() {
                                // 🔴 FIX: Using public method name here
                                bool isActive = controller.isListening.value &&
                                    controller.activeListeningLocaleId.value ==
                                        controller.getLocaleForLanguage(controller.speaker1Language.value);

                                return Text(
                                  controller.speaker1TranslatedText.value,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: controller.isSpeaking.value && !isActive
                                        ? blueColor
                                        : Colors.grey[600],
                                    fontFamily: 'NotoSansArabic',
                                  ),
                                );
                              }),
                            ),
                          ),
                          // Mic Button
                          Positioned(
                            top: 16, left: 16,
                            child: Obx(() {
                              bool isActive = controller.isListening.value &&
                                  controller.activeListeningLocaleId.value ==
                                      controller.getLocaleForLanguage(controller.speaker1Language.value);

                              return AnimatedScale(
                                scale: controller.micScale1.value,
                                duration: const Duration(milliseconds: 300),
                                child: Container(
                                  width: 56, height: 56,
                                  decoration: BoxDecoration(
                                    color: isActive ? Colors.red : blueColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      isActive ? Icons.mic : Icons.mic_none,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                    onPressed: !controller.isListening.value && !controller.isSpeaking.value
                                        ? () => controller.toggleListening(true)
                                        : null,
                                    tooltip: 'Speaker1Mic'.tr(),
                                  ),
                                ),
                              );
                            }),
                          ),
                          // Dropdown
                          Positioned(
                            top: 16, right: 16,
                            child: Obx(() => DropdownButton<String>(
                              value: controller.speaker1Language.value,
                              dropdownColor: cardColor,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                fontFamily: 'NotoSansArabic',
                              ),
                              items: controller.languages.entries.map((entry) {
                                return DropdownMenuItem<String>(
                                  value: entry.key,
                                  child: Text(entry.value),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  controller.speaker1Language.value = value;
                                  controller.speaker1Text.value = '';
                                  controller.speaker1TranslatedText.value = '';
                                }
                              },
                            )),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // -------------------------
                // NATIVE AD (Middle)
                // -------------------------
                Obx(() {
                  if (!kIsWeb && controller.isNativeAdLoaded.value && controller.nativeAd != null) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      height: 150,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color.fromRGBO(blueColor.red, blueColor.green, blueColor.blue, 0.3)),
                      ),
                      child: AdWidget(ad: controller.nativeAd!),
                    );
                  }
                  return const SizedBox.shrink();
                }),

                // -------------------------
                // SPEAKER 2 (Bottom)
                // -------------------------
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          // Translated Text
                          Positioned(
                            top: 16, left: 16, right: 16, bottom: 80,
                            child: SingleChildScrollView(
                              child: Obx(() {
                                // 🔴 FIX: Using public method name here
                                bool isActive = controller.isListening.value &&
                                    controller.activeListeningLocaleId.value ==
                                        controller.getLocaleForLanguage(controller.speaker2Language.value);

                                return Text(
                                  controller.speaker2TranslatedText.value,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: controller.isSpeaking.value && !isActive
                                        ? blueColor
                                        : Colors.grey[600],
                                    fontFamily: 'NotoSansArabic',
                                  ),
                                );
                              }),
                            ),
                          ),
                          // Mic Button
                          Positioned(
                            bottom: 16, right: 16,
                            child: Obx(() {
                              bool isActive = controller.isListening.value &&
                                  controller.activeListeningLocaleId.value ==
                                      controller.getLocaleForLanguage(controller.speaker2Language.value);

                              return AnimatedScale(
                                scale: controller.micScale2.value,
                                duration: const Duration(milliseconds: 300),
                                child: Container(
                                  width: 56, height: 56,
                                  decoration: BoxDecoration(
                                    color: isActive ? Colors.red : blueColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      isActive ? Icons.mic : Icons.mic_none,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                    onPressed: !controller.isListening.value && !controller.isSpeaking.value
                                        ? () => controller.toggleListening(false)
                                        : null,
                                    tooltip: 'Speaker2Mic'.tr(),
                                  ),
                                ),
                              );
                            }),
                          ),
                          // Dropdown
                          Positioned(
                            bottom: 16, left: 16,
                            child: Obx(() => DropdownButton<String>(
                              value: controller.speaker2Language.value,
                              dropdownColor: cardColor,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                fontFamily: 'NotoSansArabic',
                              ),
                              items: controller.languages.entries.map((entry) {
                                return DropdownMenuItem<String>(
                                  value: entry.key,
                                  child: Text(entry.value),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  controller.speaker2Language.value = value;
                                  controller.speaker2Text.value = '';
                                  controller.speaker2TranslatedText.value = '';
                                }
                              },
                            )),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // -------------------------
            // SWAP BUTTON (Center)
            // -------------------------
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: LanguageSwitcherPage.blueColor,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.swap_horiz, color: Colors.white, size: 24),
                  onPressed: controller.swapLanguages,
                  tooltip: 'SwapLanguages'.tr(),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, controller),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, VoiceController controller) {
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

          // Camera
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: textColor, size: 28),
            onPressed: () async {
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
                }
              }
            },
            tooltip: 'Camera'.tr(),
          ),

          // Users (Active)
          IconButton(
            icon: Icon(Icons.people_alt_outlined, color: blueColor, size: 28),
            onPressed: () {},
            tooltip: 'Users'.tr(),
          ),

          // Edit / Voice Notes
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
}