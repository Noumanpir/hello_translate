import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';

class OfflineTranslationController extends GetxController {
  // --- State Variables ---
  var sourceLanguage = 'English'.obs;
  var targetLanguage = 'Spanish'.obs;
  var inputText = ''.obs;
  var translatedText = ''.obs;
  var isTranslating = false.obs;

  // --- Download State Tracking ---
  // Tracks languages that are currently installed
  var downloadedModels = <String>{}.obs;
  // Tracks languages currently being downloaded (shows spinner)
  var downloadingModels = <String>{}.obs;

  final OnDeviceTranslatorModelManager _modelManager = OnDeviceTranslatorModelManager();
  final TextEditingController textController = TextEditingController();

  // --- Supported Languages Map ---
  final Map<String, TranslateLanguage> _languageMap = {
    'English': TranslateLanguage.english,
    'Spanish': TranslateLanguage.spanish,
    'French': TranslateLanguage.french,
    'German': TranslateLanguage.german,
    'Italian': TranslateLanguage.italian,
    'Portuguese': TranslateLanguage.portuguese,
    'Russian': TranslateLanguage.russian,
    'Chinese': TranslateLanguage.chinese,
    'Japanese': TranslateLanguage.japanese,
    'Korean': TranslateLanguage.korean,
    'Arabic': TranslateLanguage.arabic,
    'Hindi': TranslateLanguage.hindi,
    'Urdu': TranslateLanguage.urdu, // Added Urdu
    'Turkish': TranslateLanguage.turkish,
    'Thai': TranslateLanguage.thai,
    'Vietnamese': TranslateLanguage.vietnamese,
    'Indonesian': TranslateLanguage.indonesian,
    'Bengali': TranslateLanguage.bengali,
    'Dutch': TranslateLanguage.dutch,
    'Polish': TranslateLanguage.polish,
  };

  List<String> get supportedLanguages => _languageMap.keys.toList();

  @override
  void onInit() {
    super.onInit();
    checkDownloadedModels();
  }

  // --- Model Management Logic ---

  Future<void> checkDownloadedModels() async {
    for (var entry in _languageMap.entries) {
      bool isDownloaded = await _modelManager.isModelDownloaded(entry.value.bcpCode);
      if (isDownloaded) {
        downloadedModels.add(entry.key);
      } else {
        downloadedModels.remove(entry.key);
      }
    }
  }

  Future<void> downloadLanguage(String languageName) async {
    final code = _languageMap[languageName];
    if (code == null) return;

    // Check Internet
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('No internet connection to download model.'.tr())),
        );
      }
      return;
    }

    // Start Loading (Adds to set -> UI shows Spinner)
    downloadingModels.add(languageName);

    try {
      debugPrint('Downloading model for $languageName...');
      bool success = await _modelManager.downloadModel(code.bcpCode);
      if (success) {
        downloadedModels.add(languageName); // Update UI to show "Downloaded" state
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('$languageName downloaded for offline use.'.tr())),
          );
        }
      } else {
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('Failed to download $languageName.'.tr())),
          );
        }
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('Error downloading model.'.tr())),
        );
      }
    } finally {
      // Stop Loading (Removes from set -> UI hides Spinner)
      downloadingModels.remove(languageName);
    }
  }

  Future<void> deleteLanguage(String languageName) async {
    final code = _languageMap[languageName];
    if (code == null) return;

    try {
      await _modelManager.deleteModel(code.bcpCode);
      downloadedModels.remove(languageName); // Update UI to show Download icon again
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('$languageName model removed.'.tr())),
        );
      }
    } catch (e) {
      debugPrint('Delete error: $e');
    }
  }

  // --- Translation Logic ---

  void swapLanguages() {
    final temp = sourceLanguage.value;
    sourceLanguage.value = targetLanguage.value;
    targetLanguage.value = temp;
    if (inputText.value.isNotEmpty) translate();
  }

  Future<void> translate() async {
    if (inputText.value.isEmpty) return;

    // Check if BOTH models are present
    if (!downloadedModels.contains(sourceLanguage.value) ||
        !downloadedModels.contains(targetLanguage.value)) {

      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Text('Please download both languages to translate offline.'.tr()),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    isTranslating.value = true;

    try {
      final sourceCode = _languageMap[sourceLanguage.value]!;
      final targetCode = _languageMap[targetLanguage.value]!;

      final onDeviceTranslator = OnDeviceTranslator(
        sourceLanguage: sourceCode,
        targetLanguage: targetCode,
      );

      final result = await onDeviceTranslator.translateText(inputText.value);
      translatedText.value = result;

      await onDeviceTranslator.close();
    } catch (e) {
      translatedText.value = 'Error: $e';
    } finally {
      isTranslating.value = false;
    }
  }

  void updateSourceLanguage(String lang) {
    sourceLanguage.value = lang;
    if (inputText.value.isNotEmpty) translate();
  }

  void updateTargetLanguage(String lang) {
    targetLanguage.value = lang;
    if (inputText.value.isNotEmpty) translate();
  }

  void onTextChanged(String text) {
    inputText.value = text;
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}