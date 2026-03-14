import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart' hide Trans; // Hide Trans to avoid conflict
import 'package:firebase_analytics/firebase_analytics.dart';

import '../controllers/history_controller.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final HistoryController historyController = Get.find<HistoryController>();
    final FlutterTts flutterTts = FlutterTts();

    // Map for TTS languages (kept from your original code)
    final Map<String, String> languageMap = {
      'English': 'en', 'Spanish': 'es', 'French': 'fr', 'German': 'de',
      'Japanese': 'ja', 'Korean': 'ko', 'Portuguese': 'pt', 'Arabic': 'ar',
      'Chinese (Simplified)': 'zh-cn', 'Chinese (Traditional)': 'zh-tw',
      'Russian': 'ru', 'Italian': 'it', 'Dutch': 'nl', 'Hindi': 'hi',
      'Bengali': 'bn', 'Urdu': 'ur', 'Swahili': 'sw', 'Turkish': 'tr',
      'Vietnamese': 'vi', 'Thai': 'th', 'Greek': 'el', 'Polish': 'pl',
      'Swedish': 'sv', 'Norwegian': 'no', 'Danish': 'da', 'Finnish': 'fi',
      'Czech': 'cs', 'Hungarian': 'hu', 'Romanian': 'ro', 'Hebrew': 'he',
      'Malay': 'ms', 'Indonesian': 'id', 'Tamil': 'ta', 'Telugu': 'te',
      'Marathi': 'mr', 'Gujarati': 'gu', 'Punjabi': 'pa', 'Persian': 'fa',
      'Ukrainian': 'uk', 'Amharic': 'am', 'Zulu': 'zu', 'Xhosa': 'xh',
      'Yoruba': 'yo', 'Hausa': 'ha', 'Somali': 'so', 'Igbo': 'ig',
      'Nepali': 'ne', 'Sinhala': 'si', 'Khmer': 'km', 'Lao': 'lo',
      'Burmese': 'my', 'Tagalog': 'tl', 'Albanian': 'sq', 'Serbian': 'sr',
      'Croatian': 'hr', 'Bosnian': 'bs', 'Slovak': 'sk', 'Slovenian': 'sl',
      'Estonian': 'et', 'Latvian': 'lv', 'Lithuanian': 'lt', 'Georgian': 'ka',
      'Armenian': 'hy', 'Azerbaijani': 'az', 'Kazakh': 'kk', 'Uzbek': 'uz',
      'Turkmen': 'tk', 'Kyrgyz': 'ky', 'Tajik': 'tg', 'Mongolian': 'mn',
      'Pashto': 'ps', 'Dari': 'fa-af', 'Kurdish': 'ku', 'Maltese': 'mt',
      'Icelandic': 'is', 'Irish': 'ga', 'Welsh': 'cy', 'Macedonian': 'mk',
      'Bulgarian': 'bg', 'Belarusian': 'be', 'Galician': 'gl', 'Catalan': 'ca',
      'Basque': 'eu', 'Yiddish': 'yi', 'Esperanto': 'eo',
    };

    FirebaseAnalytics.instance.logScreenView(screenName: 'FavoritesScreen');

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final backgroundColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Favorites'.tr(),
          style: TextStyle(
            color: textColor,
            fontFamily: 'NotoSansArabic',
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: blueColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Favorites'.tr(),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'NotoSansArabic',
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      try {
                        await historyController.clearFavorites();
                        if (Get.context != null) {
                          ScaffoldMessenger.of(Get.context!).showSnackBar(
                            SnackBar(content: Text('FavoritesCleared'.tr())),
                          );
                        }
                      } catch (e) {
                        debugPrint('Clear favorites error: $e');
                        if (Get.context != null) {
                          ScaffoldMessenger.of(Get.context!).showSnackBar(
                            SnackBar(content: Text('ErrorClearingFavorites'.tr())),
                          );
                        }
                      }
                    },
                    child: Text(
                      'Clear Favorites'.tr(), // Fixed missing key in original code? Or use 'Clear Favorites'
                      style: TextStyle(
                        color: blueColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'NotoSansArabic',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // List
              Expanded(
                child: Obx(() {
                  if (historyController.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final favorites = historyController.favorites; // Getter we made in Batch 1

                  if (favorites.isEmpty) {
                    return Text(
                      'NoFavoritesYet'.tr(),
                      style: TextStyle(
                        color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                        fontSize: 16,
                        fontFamily: 'NotoSansArabic',
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final translation = favorites[index];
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
                                      fontFamily: 'NotoSansArabic',
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.star, color: Colors.yellow, size: 20),
                                  onPressed: () async {
                                    await historyController.toggleFavorite(translation);
                                  },
                                  tooltip: 'RemoveFavorite'.tr(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${translation.targetLanguage}: ${translation.translatedText}',
                              style: TextStyle(
                                color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                                fontSize: 14,
                                fontFamily: 'NotoSansArabic',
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
                                      await flutterTts.setLanguage(languageMap[translation.targetLanguage] ?? 'en');
                                      await flutterTts.speak(translation.translatedText);
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('TTSError'.tr())),
                                        );
                                      }
                                    }
                                  },
                                  tooltip: 'PlayAudio'.tr(),
                                ),
                                IconButton(
                                  icon: Icon(Icons.copy_outlined, color: textColor, size: 20),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: translation.translatedText)).then((_) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('TextCopied'.tr())),
                                        );
                                      }
                                    });
                                  },
                                  tooltip: 'Copy'.tr(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}