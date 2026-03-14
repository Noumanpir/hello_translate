import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:file_picker/file_picker.dart';
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:translator/translator.dart' hide Translation;
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:easy_localization/easy_localization.dart';

import 'history_controller.dart';

class PdfController extends GetxController {
  // Services
  final _translator = GoogleTranslator();
  final HistoryController _historyController = Get.find<HistoryController>();

  // State
  var extractedText = ''.obs;
  var translatedText = ''.obs;
  var sourceLanguage = 'English'.obs;
  var targetLanguage = 'Spanish'.obs;
  var isLoading = false.obs; // Tracks if we are working

  // Language Map
  final Map<String, String> languageMap = {
    'Afrikaans': 'af', 'Amharic': 'am', 'Arabic': 'ar', 'Assamese': 'as',
    'Azerbaijani': 'az', 'Belarusian': 'be', 'Bulgarian': 'bg', 'Bengali': 'bn',
    'Bosnian': 'bs', 'Catalan': 'ca', 'Czech': 'cs', 'Welsh': 'cy',
    'Danish': 'da', 'German': 'de', 'Greek': 'el', 'English': 'en',
    'Esperanto': 'eo', 'Spanish': 'es', 'Estonian': 'et', 'Basque': 'eu',
    'Persian': 'fa', 'Dari': 'fa-af', 'Finnish': 'fi', 'French': 'fr',
    'Irish': 'ga', 'Galician': 'gl', 'Gujarati': 'gu', 'Hausa': 'ha',
    'Hebrew': 'he', 'Hindi': 'hi', 'Croatian': 'hr', 'Hungarian': 'hu',
    'Armenian': 'hy', 'Indonesian': 'id', 'Igbo': 'ig', 'Icelandic': 'is',
    'Italian': 'it', 'Japanese': 'ja', 'Georgian': 'ka', 'Kazakh': 'kk',
    'Khmer': 'km', 'Kannada': 'kn', 'Korean': 'ko', 'Kurdish': 'ku',
    'Kyrgyz': 'ky', 'Lao': 'lo', 'Lithuanian': 'lt', 'Latvian': 'lv',
    'Macedonian': 'mk', 'Malayalam': 'ml', 'Mongolian': 'mn', 'Marathi': 'mr',
    'Malay': 'ms', 'Maltese': 'mt', 'Burmese': 'my', 'Nepali': 'ne',
    'Dutch': 'nl', 'Norwegian': 'no', 'Odia': 'or', 'Punjabi': 'pa',
    'Polish': 'pl', 'Pashto': 'ps', 'Portuguese': 'pt', 'Romanian': 'ro',
    'Russian': 'ru', 'Sindhi': 'sd', 'Sinhala': 'si', 'Slovak': 'sk',
    'Slovenian': 'sl', 'Somali': 'so', 'Albanian': 'sq', 'Serbian': 'sr',
    'Swahili': 'sw', 'Swedish': 'sv', 'Tamil': 'ta', 'Telugu': 'te',
    'Thai': 'th', 'Tagalog': 'tl', 'Turkish': 'tr', 'Ukrainian': 'uk',
    'Urdu': 'ur', 'Uzbek': 'uz', 'Vietnamese': 'vi', 'Xhosa': 'xh',
    'Yiddish': 'yi', 'Yoruba': 'yo', 'Zulu': 'zu',
    'Chinese (Simplified)': 'zh-cn', 'Chinese (Traditional)': 'zh-tw',
    'Breton': 'br', 'Corsican': 'co', 'Dzongkha': 'dz', 'Fula': 'ff',
    'Faroese': 'fo', 'Javanese': 'jv', 'Kalaallisut': 'kl', 'Samoan': 'sm',
    'Shona': 'sn', 'Sundanese': 'su', 'Tigrinya': 'ti', 'Tongan': 'to',
    'Uyghur': 'ug', 'Volapük': 'vo', 'Wolof': 'wo',
  };


  Future<int> _getApiLevel() async {
    try {
      if (Platform.isAndroid) {
        return (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      }
      return 0;
    } catch (e) {
      return 33; // Default to newer API behavior on error
    }
  }

  Future<bool> _requestPermissions() async {
    // Android 13+ (API 33) does not use Permission.storage for file picking
    if (Platform.isAndroid && (await _getApiLevel()) <= 32) {
      if (await Permission.storage.status.isDenied || await Permission.storage.status.isPermanentlyDenied) {
        var status = await Permission.storage.request();
        if (!status.isGranted) {
          extractedText.value = 'Permission denied. Please enable storage permission in settings.';
          if (status.isPermanentlyDenied) {
            openAppSettings();
          }
          return false;
        }
      }
    }
    return true;
  }

  Future<void> pickAndExtractPdf() async {
    if (!await _requestPermissions()) return;

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        String pdfPath = result.files.single.path!;

        // Show status to user
        extractedText.value = 'Reading PDF...';
        translatedText.value = ''; // Clear previous translation
        isLoading.value = true;

        try {
          String text = await ReadPdfText.getPDFtext(pdfPath);

          if (text.isEmpty) {
            extractedText.value = 'No text found in this PDF (it might be an image).';
            isLoading.value = false;
          } else {
            extractedText.value = text;
            // Automatically start translating once extracted
            await translateText(text);
          }
        } catch (e) {
          extractedText.value = 'Error reading PDF: $e';
          isLoading.value = false;
        }
      } else {
        // User canceled picker
        if (extractedText.value == 'Reading PDF...') {
          extractedText.value = 'No PDF selected.';
        }
      }
    } catch (e) {
      extractedText.value = 'Error picking file: $e';
      isLoading.value = false;
    }
  }


  Future<void> translateText(String text) async {
    if (text.isEmpty) return;

    try {
      translatedText.value = 'Translating...'; // Show status

      // Limit text length (Google Translate limit approx 5000 chars)
      String inputText = text.length > 4500 ? text.substring(0, 4500) : text;

      String? srcCode = languageMap[sourceLanguage.value];
      String? tgtCode = languageMap[targetLanguage.value];

      if (srcCode == null || tgtCode == null) {
        translatedText.value = 'Error: Language not supported.';
        return;
      }

      var translation = await _translator.translate(
          inputText,
          from: srcCode,
          to: tgtCode
      );

      translatedText.value = translation.text;

      await _historyController.saveTranslation(Translation(
        sourceText: inputText,
        translatedText: translation.text,
        sourceLanguage: sourceLanguage.value,
        targetLanguage: targetLanguage.value,
        type: 'pdf',
        timestamp: DateTime.now(),
      ));

    } catch (e) {
      translatedText.value = 'Translation failed: Please check your internet connection.';
      debugPrint('Translation error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void swapLanguages() {
    final temp = sourceLanguage.value;
    sourceLanguage.value = targetLanguage.value;
    targetLanguage.value = temp;

    _updateLocale(sourceLanguage.value);

    // If we have text, re-translate immediately
    if (extractedText.value.isNotEmpty &&
        !extractedText.value.startsWith('Reading') &&
        !extractedText.value.startsWith('Error') &&
        !extractedText.value.startsWith('No text')) {
      translateText(extractedText.value);
    }
  }

  void updateSourceLanguage(String newValue) {
    sourceLanguage.value = newValue;
    _updateLocale(newValue);
    if (extractedText.value.isNotEmpty &&
        !extractedText.value.startsWith('Reading') &&
        !extractedText.value.startsWith('Error')) {
      translateText(extractedText.value);
    }
  }

  void updateTargetLanguage(String newValue) {
    targetLanguage.value = newValue;
    if (extractedText.value.isNotEmpty &&
        !extractedText.value.startsWith('Reading') &&
        !extractedText.value.startsWith('Error')) {
      translateText(extractedText.value);
    }
  }

  void _updateLocale(String languageName) {
    if (Get.context != null && languageMap.containsKey(languageName)) {
      Get.context!.setLocale(Locale(languageMap[languageName]!));
    }
  }
}