import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Trans;
import 'package:translator/translator.dart' hide Translation;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:easy_localization/easy_localization.dart';

import '../utils/language_utils.dart';
import 'history_controller.dart';

// Mock OfflineTranslator (Kept from your code)
class OfflineTranslator {
  Future<String> translate(String text, String sourceLang, String targetLang, BuildContext? context) async {
    return 'Offline: $text';
  }

  Future<String> downloadModel(String sourceLang, String targetLang, BuildContext? context) async {
    return 'Successfully downloaded model';
  }

  void dispose() {}
}

class TextTranslationController extends GetxController {
  // Services
  final GoogleTranslator _onlineTranslator = GoogleTranslator();
  final OfflineTranslator _offlineTranslator = OfflineTranslator();
  final FlutterTts _tts = FlutterTts();
  final HistoryController _historyController = Get.find<HistoryController>();

  // Text Controllers
  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  // State
  var sourceLanguage = ''.obs;
  var targetLanguage = ''.obs;
  var offlineMode = false.obs;

  var translatedText = ''.obs;
  var sourceText = ''.obs;
  var isTranslating = false.obs;
  var isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    textController.addListener(_onTextChanged);
  }

  void initialize(String src, String tgt, bool offline) {
    sourceLanguage.value = src;
    targetLanguage.value = tgt;
    offlineMode.value = offline;
    _initializeTts();
  }

  void _onTextChanged() {
    isTyping.value = textController.text.trim().isNotEmpty;
  }

  Future<void> _initializeTts() async {
    try {
      String languageCode = LanguageUtils.getTranslationCode(targetLanguage.value);
      List<dynamic> supportedLanguages = await _tts.getLanguages;

      if (!supportedLanguages.contains(languageCode)) {
        languageCode = 'en';
        debugPrint('TTS not supported for ${targetLanguage.value}, using English.');
      }

      await _tts.setLanguage(languageCode);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (e) {
      debugPrint('TTS initialization error: $e');
    }
  }

  Future<void> translateText() async {
    if (textController.text.trim().isEmpty) {
      translatedText.value = 'Please enter text to translate'.tr();
      textController.text = translatedText.value;
      return;
    }

    isTranslating.value = true;
    sourceText.value = textController.text;
    focusNode.unfocus();

    try {
      String translation;
      if (offlineMode.value) {
        translation = await _offlineTranslator.translate(
          textController.text,
          sourceLanguage.value,
          targetLanguage.value,
          Get.context,
        );
      } else {
        final result = await _onlineTranslator.translate(
          textController.text,
          from: LanguageUtils.getTranslationCode(sourceLanguage.value),
          to: LanguageUtils.getTranslationCode(targetLanguage.value),
        );
        translation = result.text;
      }

      translatedText.value = translation;
      textController.text = translation;
      isTranslating.value = false;

      // Save History
      await _historyController.saveTranslation(Translation(
        sourceText: sourceText.value,
        translatedText: translation,
        sourceLanguage: sourceLanguage.value,
        targetLanguage: targetLanguage.value,
        type: 'text',
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('Translation error: $e');
      translatedText.value = 'Error: Translation failed'.tr();
      textController.text = translatedText.value;
      isTranslating.value = false;
    }
  }

  void clearText() {
    textController.clear();
    translatedText.value = '';
    sourceText.value = '';
    isTyping.value = false;

    // Return result on back
    Get.back(result: {
      'sourceLanguage': sourceLanguage.value,
      'targetLanguage': targetLanguage.value,
    });
  }

  void copyText() {
    if (textController.text.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: textController.text)).then((_) {
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('textCopied'.tr())),
          );
        }
      });
    }
  }

  void shareText() {
    if (textController.text.isNotEmpty) {
      Share.share(textController.text, subject: 'text'.tr());
    }
  }

  void speakText() {
    if (textController.text.isNotEmpty) {
      _tts.speak(textController.text);
    }
  }

  // Language Logic
  void swapLanguages() {
    final temp = sourceLanguage.value;
    sourceLanguage.value = targetLanguage.value;
    targetLanguage.value = temp;

    translatedText.value = '';
    sourceText.value = '';
    textController.clear();
    isTyping.value = false;

    if (Get.context != null) {
      Get.context!.setLocale(Locale(LanguageUtils.getLocaleCode(sourceLanguage.value)));
    }
    _initializeTts();
  }

  void updateSourceLanguage(String newLanguage) {
    sourceLanguage.value = newLanguage;
    translatedText.value = '';
    sourceText.value = '';
    textController.clear();
    isTyping.value = false;
    if (Get.context != null) {
      Get.context!.setLocale(Locale(LanguageUtils.getLocaleCode(newLanguage)));
    }
  }

  void updateTargetLanguage(String newLanguage) {
    targetLanguage.value = newLanguage;
    translatedText.value = '';
    sourceText.value = '';
    textController.clear();
    isTyping.value = false;
    _initializeTts();
  }

  @override
  void onClose() {
    textController.dispose();
    focusNode.dispose();
    _offlineTranslator.dispose();
    _tts.stop();
    super.onClose();
  }
}