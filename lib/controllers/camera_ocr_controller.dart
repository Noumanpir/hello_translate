import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:translator/translator.dart' hide Translation;
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/language_utils.dart';
import 'history_controller.dart';

class CameraOcrController extends GetxController {
  // Logic Dependencies
  final _textRecognizers = {
    'latin': TextRecognizer(script: TextRecognitionScript.latin),
    'chinese': TextRecognizer(script: TextRecognitionScript.chinese),
    'japanese': TextRecognizer(script: TextRecognitionScript.japanese),
    'korean': TextRecognizer(script: TextRecognitionScript.korean),
  };
  final _translator = GoogleTranslator();
  final _picker = ImagePicker();
  final HistoryController _historyController = Get.find<HistoryController>();

  // State Variables
  var selectedSourceLanguage = 'English'.obs;
  var selectedTargetLanguage = 'Spanish'.obs;
  var extractedText = ''.obs;
  var translatedText = ''.obs;
  var isProcessing = false.obs;
  var isFavorite = false.obs;
  var selectedImage = Rxn<File>();

  @override
  void onClose() {
    for (var recognizer in _textRecognizers.values) {
      recognizer.close();
    }
    super.onClose();
  }

  // Initialize data when screen opens
  void initialize({XFile? initialImage, String? src, String? tgt}) {
    if (src != null) selectedSourceLanguage.value = src;
    if (tgt != null) selectedTargetLanguage.value = tgt;

    if (initialImage != null) {
      selectedImage.value = File(initialImage.path);
      processImage(initialImage);
    } else {
      // If no image passed, trigger scan automatically
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scanImage();
      });
    }
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Text('CameraPermissionDenied'.tr()),
            action: status.isPermanentlyDenied
                ? SnackBarAction(
              label: 'openSettings'.tr(),
              onPressed: () => openAppSettings(),
            )
                : null,
          ),
        );
      }
      return false;
    }
    return true;
  }

  Future<void> scanImage() async {
    if (await _requestPermission()) {
      try {
        final image = await _picker.pickImage(source: ImageSource.camera);
        if (image != null) {
          selectedImage.value = File(image.path);
          await processImage(image);
        }
      } catch (e) {
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('cameraError'.tr(namedArgs: {'error': e.toString()}))),
          );
        }
      }
    }
  }

  Future<void> processImage(XFile image) async {
    isProcessing.value = true;
    extractedText.value = '';
    translatedText.value = '';
    isFavorite.value = false;

    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final selectedScript = LanguageUtils.getScriptType(selectedSourceLanguage.value);
      final recognizer = _textRecognizers[selectedScript] ?? _textRecognizers['latin']!;

      final recognizedText = await recognizer.processImage(inputImage);
      final text = _combineTextBlocks(recognizedText);

      extractedText.value = text.isEmpty
          ? 'noTextDetected'.tr()
          : text.trim();

      if (text.isNotEmpty) {
        await translate();
      }
    } catch (e) {
      extractedText.value = 'imageProcessingError'.tr(namedArgs: {'error': e.toString()});
    } finally {
      isProcessing.value = false;
    }
  }

  String _combineTextBlocks(RecognizedText recognizedText) {
    var text = '';
    for (var block in recognizedText.blocks) {
      for (var line in block.lines) {
        text += '${line.text}\n';
      }
    }
    return text.trim();
  }

  Future<void> translate() async {
    if (extractedText.value.isEmpty || extractedText.value.contains('No text detected')) {
      translatedText.value = 'noTextToTranslate'.tr();
      return;
    }

    isProcessing.value = true;

    try {
      final sourceCode = LanguageUtils.getTranslationCode(selectedSourceLanguage.value);
      final targetCode = LanguageUtils.getTranslationCode(selectedTargetLanguage.value);

      final translation = await _translator.translate(
        extractedText.value,
        from: sourceCode,
        to: targetCode,
      );

      translatedText.value = translation.text;

      final translationObj = Translation(
        sourceText: extractedText.value,
        translatedText: translation.text,
        sourceLanguage: selectedSourceLanguage.value,
        targetLanguage: selectedTargetLanguage.value,
        type: 'ocr',
        timestamp: DateTime.now(),
        isFavorite: isFavorite.value,
      );

      await _historyController.saveTranslation(translationObj);
    } catch (e) {
      translatedText.value = 'translationError'.tr(namedArgs: {'error': e.toString()});
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> toggleFavorite() async {
    isFavorite.value = !isFavorite.value;
    await _historyController.toggleFavorite(Translation(
      sourceText: extractedText.value,
      translatedText: translatedText.value,
      sourceLanguage: selectedSourceLanguage.value,
      targetLanguage: selectedTargetLanguage.value,
      type: 'ocr',
      timestamp: DateTime.now(),
      isFavorite: isFavorite.value,
    ));
  }

  void swapLanguages() async {
    final temp = selectedSourceLanguage.value;
    selectedSourceLanguage.value = selectedTargetLanguage.value;
    selectedTargetLanguage.value = temp;
    isFavorite.value = false;

    await _updateLocale(selectedSourceLanguage.value);

    if (extractedText.value.isNotEmpty && !extractedText.value.contains('No text detected')) {
      await translate();
    }
  }

  void updateSourceLanguage(String newValue) async {
    selectedSourceLanguage.value = newValue;
    isFavorite.value = false;
    await _updateLocale(newValue);
    if (extractedText.value.isNotEmpty && !extractedText.value.contains('No text detected')) {
      await translate();
    }
  }

  void updateTargetLanguage(String newValue) {
    selectedTargetLanguage.value = newValue;
    isFavorite.value = false;
    if (extractedText.value.isNotEmpty && !extractedText.value.contains('No text detected')) {
      translate();
    }
  }

  Future<void> _updateLocale(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language);
    if (Get.context != null) {
      await Get.context!.setLocale(LanguageUtils.getLocale(language));
    }
  }
}