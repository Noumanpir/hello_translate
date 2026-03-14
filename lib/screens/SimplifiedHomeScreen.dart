import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../controllers/home_controller.dart';
import '../controllers/history_controller.dart';
import '../utils/offline_translation.dart'; // contains buildOfflineModeWidget
import '../utils/language_utils.dart';
import '../widgets/CommonAppBar.dart';
import '../widgets/NativeAdWidget.dart';
import 'favorite_screen.dart';
import 'offline_translation_screen.dart'; // FavoritesScreen

class TranslateHomePage extends StatelessWidget {
  const TranslateHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject Controllers
    final HomeController controller = Get.put(HomeController());
    final HistoryController historyController = Get.find<HistoryController>();
    final FlutterTts tts = FlutterTts();

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final backgroundColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final screenWidth = MediaQuery.of(context).size.width;
    final spacing = screenWidth * 0.02;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => CommonAppBar(
          sourceLanguage: controller.sourceLanguage.value,
          targetLanguage: controller.targetLanguage.value,
          onSwapPressed: controller.swapLanguages,
          onSourceLanguageChanged: (val) {
            if (val != null) controller.updateSourceLanguage(val);
          },
          onTargetLanguageChanged: (val) {
            if (val != null) controller.updateTargetLanguage(val);
          },
          onFavoritePressed: () {
            Get.to(() => const FavoritesScreen());
          },
        )),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main Text Input Area (Navigates to Text Translation)
                GestureDetector(
                  onTap: controller.openTextTranslation,
                  child: Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.4,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          Text(
                            'Start typing...'.tr(),
                            style: TextStyle(
                              color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                              fontFamily: 'NotoSans',
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: screenWidth * 0.4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Gallery
                                  _circleIconButton(
                                    context,
                                    Icons.image_outlined,
                                    blueColor,
                                    controller.openImagePicker,
                                    'Insert image'.tr(),
                                  ),
                                  SizedBox(width: spacing),
                                  // Camera OCR
                                  _circleIconButton(
                                    context,
                                    Icons.camera_alt_outlined,
                                    blueColor,
                                    controller.openCameraOcr,
                                    'Take photo'.tr(),
                                  ),
                                  SizedBox(width: spacing),
                                  // Voice
                                  _circleIconButton(
                                    context,
                                    Icons.mic_none,
                                    blueColor,
                                    controller.openMicScreen,
                                    'Voice input'.tr(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Native Ad
                Obx(() {
                  if (!kIsWeb && !controller.offlineMode.value) {
                    return Column(
                      children: [
                        NativeAdWidget(adUnitId: controller.nativeAdUnitId),
                        const SizedBox(height: 24),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                }),

                // Translate Button

                buildOfflineModeWidget(
                  offlineMode: false, // Static value
                  textColor: textColor,
                  blueColor: blueColor,
                  backgroundColor: backgroundColor,
                  secondaryBackgroundColor: isDarkTheme ? const Color(0xFF2E2E2E) : Colors.grey[300]!,

                  onChanged: () {
                    controller.showRewardedAd(() {
                      Get.to(() => const OfflineTranslationScreen());
                    });
                  },

                  context: context,
                  showAds: controller.showRewardedAd,
                ),

                const SizedBox(height: 24),

                // PDF Translator Button
                InkWell(
                  onTap: controller.openPdfTranslator,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 60,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.picture_as_pdf, color: textColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Translate PDFs'.tr(),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'NotoSans',
                            ),
                          ),
                        ),

                        Icon(
                            Icons.arrow_forward_ios,
                            color: Color.fromRGBO(textColor.red, textColor.green, textColor.blue, 0.5),
                            size: 16
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // History Header

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'History'.tr(),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'NotoSans',
                      ),
                    ),
                    TextButton(
                      onPressed: controller.clearHistoryDebounced,
                      child: Text(
                        'Clear History'.tr(),
                        style: TextStyle(
                          color: blueColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'NotoSans',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // History List (Using HistoryController)
                Obx(() {
                  if (historyController.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final translations = historyController.history;

                  if (translations.isEmpty) {
                    return Text(
                      'No translations yet'.tr(),
                      style: TextStyle(
                        color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                        fontSize: 16,
                      ),
                    );
                  }

                  return Column(
                    children: translations.map((translation) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${translation.sourceLanguage}: ${translation.sourceText}',
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      fontFamily: 'NotoSans',
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    translation.isFavorite ? Icons.star : Icons.star_border,
                                    color: Colors.yellow,
                                    size: 20,
                                  ),
                                  onPressed: () => historyController.toggleFavorite(translation),
                                  tooltip: 'Favorite'.tr(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${translation.targetLanguage}: ${translation.translatedText}',
                              style: TextStyle(
                                color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                                fontSize: 14,
                                fontFamily: 'NotoSans',
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.volume_up, color: textColor, size: 20),
                                  onPressed: () async {
                                    try {
                                      // Get proper language code from target language
                                      String langCode = LanguageUtils.getTranslationCode(translation.targetLanguage);
                                      await tts.setLanguage(langCode);
                                      await tts.speak(translation.translatedText);
                                    } catch (e) { debugPrint('TTS error: $e'); }
                                  },
                                  tooltip: 'Play audio'.tr(),
                                ),
                                IconButton(
                                  icon: Icon(Icons.copy_outlined, color: textColor, size: 20),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: translation.translatedText));
                                  },
                                  tooltip: 'Copy'.tr(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, controller),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, HomeController controller) {
    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final screenWidth = MediaQuery.of(context).size.width;

    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 8.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[300]!, width: 1),
          ),
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: const Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavIcon(
                context, Icons.home, blueColor, 'Home'.tr(),
                    () {
                  FirebaseAnalytics.instance.logEvent(name: 'select_content', parameters: {'content_type': 'nav_icon', 'item_id': 'home'});
                }
            ),
            _buildNavIcon(
                context, Icons.camera_alt_outlined, textColor, 'Camera'.tr(),
                controller.openCameraUI
            ),
            _buildNavIcon(
                context, Icons.people_alt_outlined, textColor, 'Users'.tr(),
                controller.openUsers
            ),
            _buildNavIcon(
                context, Icons.edit_outlined, textColor, 'Edit'.tr(),
                controller.openEdit
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(BuildContext context, IconData icon, Color color, String tooltip, VoidCallback onPressed) {
    final screenWidth = MediaQuery.of(context).size.width;
    final iconSize = screenWidth * 0.07;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: color, size: iconSize.clamp(24.0, 28.0)),
          ),
        ),
      ),
    );
  }

  Widget _circleIconButton(BuildContext context, IconData icon, Color bg, VoidCallback onPressed, String tooltip) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonSize = screenWidth * 0.08;
    final iconSize = screenWidth * 0.05;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(buttonSize / 2),
        child: Container(
          width: buttonSize.clamp(30.0, 40.0),
          height: buttonSize.clamp(30.0, 40.0),
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: iconSize.clamp(18.0, 22.0)),
        ),
      ),
    );
  }
}