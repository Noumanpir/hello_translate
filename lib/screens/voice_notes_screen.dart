import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for kDebugMode
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../controllers/voice_notes_controller.dart';
import '../widgets/CommonAppBar.dart';
import '../widgets/NativeAdWidget.dart';

// Navigation Screens
import 'SimplifiedHomeScreen.dart';
import 'conversation_screen.dart'; // LanguageSwitcherPage

class SpeakNameScreen extends StatelessWidget {
  const SpeakNameScreen({super.key});

  static const blueColor = Color(0xFF0A6EFF);
  static const blueDark = Color(0xFF001A4D);

  @override
  Widget build(BuildContext context) {
    final VoiceNotesController controller = Get.put(VoiceNotesController());

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final bgColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;
    final controlBgColor = isDarkTheme ? const Color(0xFF2E2E2E) : Colors.grey[300]!;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final secondaryTextColor = isDarkTheme ? Colors.grey[400]! : Colors.grey[600]!;
    final primaryBlue = theme.iconTheme.color ?? blueColor;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => CommonAppBar(
          sourceLanguage: controller.selectedLanguage.value,
          targetLanguage: null,
          onSourceLanguageChanged: (newLanguage) {
            if (newLanguage != null) controller.updateLanguage(newLanguage);
          },
          onTargetLanguageChanged: null,
          onSwapPressed: null,
        )),
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isLandscape = orientation == Orientation.landscape;
          final textBoxRadius = isLandscape ? 16.0 : 24.0;

          return Column(
            children: [
              Expanded(
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.all(Radius.circular(textBoxRadius)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.1),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(() => Text(
                              'Speaking in: ${controller.selectedLanguage.value}'.tr(namedArgs: {'language': controller.selectedLanguage.value}),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                                fontSize: 16,
                                fontFamily: 'NotoSansArabic',
                              ),
                            )),
                            const SizedBox(height: 10),

                            // Text Area
                            Obx(() {
                              if (controller.textSegments.isEmpty && controller.currentText.value.isEmpty) {
                                return Text(
                                  'Tap the microphone to start speaking...'.tr(),
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: secondaryTextColor,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'NotoSansArabic',
                                  ),
                                );
                              }

                              return RichText(
                                text: TextSpan(
                                  style: DefaultTextStyle.of(context).style,
                                  children: [
                                    ...controller.textSegments.map((segment) => TextSpan(
                                      text: '${segment['text']} ',
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: textColor,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'NotoSansArabic',
                                      ),
                                    )),
                                    if (controller.isListening.value && controller.currentText.value.isNotEmpty)
                                      TextSpan(
                                        text: '${controller.currentText.value}...',
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: secondaryTextColor,
                                          fontWeight: FontWeight.w400,
                                          fontStyle: FontStyle.italic,
                                          fontFamily: 'NotoSansArabic',
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),

                      // Copy Button
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: _buildAnimatedIcon(
                          context,
                          controller,
                          icon: Icons.copy,
                          onPressed: controller.copyTextToClipboard,
                          isMicIcon: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Native Ad
              NativeAdWidget(
                adUnitId: kDebugMode
                    ? 'ca-app-pub-8523132132584450/4686559588'
                    : 'ca-app-pub-8523132132584450/4686559588',
              ),

              // Controls
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: controlBgColor,
                  borderRadius: const BorderRadius.all(Radius.circular(24)),
                  boxShadow: const [
                    BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.2), blurRadius: 10, offset: Offset(0, 5)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Mic Toggle
                    Obx(() => _buildAnimatedIcon(
                      context,
                      controller,
                      icon: controller.isListening.value ? Icons.stop : Icons.mic,
                      onPressed: () {
                        controller.iconSizeController.forward().then((_) => controller.iconSizeController.reverse());
                        if (!controller.isListening.value) {
                          controller.startListening();
                        } else {
                          controller.pauseListening();
                        }
                      },
                      isMicIcon: true,
                    )),

                    // Wave Animation & Timer
                    Flexible(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: isLandscape ? 140 : 110,
                            height: 30,
                            child: AnimatedBuilder(
                              animation: controller.waveAnimation,
                              builder: (context, child) {
                                return CustomPaint(
                                  painter: VoiceWavePainter(
                                    color: primaryBlue,
                                    // Use sound level from controller
                                    soundLevel: controller.isListening.value ? controller.soundLevel.value : 0.0,
                                    animationValue: controller.waveAnimation.value,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() => Text(
                            _formatDuration(controller.elapsed.value),
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color,
                              fontFamily: 'RobotoMono',
                              fontSize: 12,
                            ),
                          )),
                        ],
                      ),
                    ),

                    // Delete Button
                    _buildAnimatedIcon(
                      context,
                      controller,
                      icon: Icons.delete,
                      onPressed: controller.clearTextAndReset,
                      isMicIcon: false,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, controller),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, VoiceNotesController controller) {
    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final primaryBlue = theme.iconTheme.color ?? blueColor;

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
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: textColor, size: 28),
            onPressed: controller.openCamera,
            tooltip: 'Camera'.tr(),
          ),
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
          IconButton(
            icon: Icon(Icons.edit_outlined, color: primaryBlue, size: 28),
            onPressed: () {}, // Already here
            tooltip: 'Edit'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedIcon(BuildContext context, VoiceNotesController controller, {
    required IconData icon,
    required VoidCallback onPressed,
    required bool isMicIcon,
  }) {
    final primaryBlue = Theme.of(context).iconTheme.color ?? SpeakNameScreen.blueColor;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final iconBgColor = isMicIcon ? primaryBlue : (isDarkTheme ? Colors.grey[700]! : Colors.grey[400]!);
    const iconSize = 36.0;

    return AnimatedBuilder(
      animation: controller.iconSizeAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: controller.iconSizeAnimation.value,
          child: Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.3), offset: Offset(2, 2), blurRadius: 4, spreadRadius: 1),
                BoxShadow(color: Color.fromRGBO(255, 255, 255, 0.1), offset: Offset(-2, -2), blurRadius: 4, spreadRadius: 1),
              ],
            ),
            child: IconButton(
              icon: Icon(icon, color: Colors.white, size: iconSize * 0.6),
              onPressed: onPressed,
              padding: EdgeInsets.zero,
              splashRadius: iconSize / 2,
              splashColor: isDarkTheme ? Colors.white : Colors.black,
              highlightColor: Colors.transparent,
            ),
          ),
        );
      },
    );
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

class VoiceWavePainter extends CustomPainter {
  final Color color;
  final double soundLevel;
  final double animationValue;

  VoiceWavePainter({
    required this.color,
    required this.soundLevel,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final barCount = 5;
    final barWidth = size.width / (barCount * 2 - 1);
    final maxHeight = size.height;

    for (int i = 0; i < barCount; i++) {
      final double amplitude = soundLevel * (1.0 - (i / barCount)) * maxHeight * 0.5;
      final double animatedHeight = amplitude * (0.5 + 0.5 * math.sin(animationValue * math.pi * 2 + i));
      final double barHeight = animatedHeight.clamp(2.0, maxHeight);

      final x = i * barWidth * 2;
      final rect = Rect.fromLTWH(x, (size.height - barHeight) / 2, barWidth, barHeight);
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant VoiceWavePainter oldDelegate) {
    return oldDelegate.soundLevel != soundLevel || oldDelegate.animationValue != animationValue;
  }
}