import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:translator/translator.dart' hide Translation;
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../utils/language_utils.dart';
import 'history_controller.dart';

class ImageOcrController extends GetxController {
  // Services
  final _picker = ImagePicker();
  final _translator = GoogleTranslator();
  final HistoryController _historyController = Get.find<HistoryController>();

  final _textRecognizers = {
    'latin': TextRecognizer(script: TextRecognitionScript.latin),
    'chinese': TextRecognizer(script: TextRecognitionScript.chinese),
    'japanese': TextRecognizer(script: TextRecognitionScript.japanese),
    'korean': TextRecognizer(script: TextRecognitionScript.korean),
  };

  // State
  var selectedSourceLanguage = 'English'.obs;
  var selectedTargetLanguage = 'Spanish'.obs;
  var extractedText = ''.obs;
  var translatedText = ''.obs;
  var isProcessing = false.obs;
  var isFavorite = false.obs;
  var selectedImage = Rxn<File>();

  // ---------------------------------------------------------------------------
  // 📢 NATIVE AD LOGIC
  // ---------------------------------------------------------------------------
  NativeAd? nativeAd;
  var isNativeAdLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Load Native Ad if not web
    // Check 'kIsWeb' is usually done via Get.platform or foundation,
    // but here we can just use the condition passed from UI or check platform.
    if (!GetPlatform.isWeb) {
      _loadNativeAd();
    }
  }

  void _loadNativeAd() {
    nativeAd = NativeAd(
      adUnitId: 'ca-app-pub-8523132132584450/4686559588',
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAdLoaded.value = true;
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Native ad failed to load: $error');
          ad.dispose();
          isNativeAdLoaded.value = false;
        },
      ),
    );
    nativeAd!.load();
  }

  @override
  void onClose() {
    for (var recognizer in _textRecognizers.values) {
      recognizer.close();
    }
    nativeAd?.dispose();
    super.onClose();
  }

  // Initialize from parameters
  void initialize({XFile? initialImage, String? src, String? tgt}) {
    if (src != null) selectedSourceLanguage.value = src;
    if (tgt != null) selectedTargetLanguage.value = tgt;

    if (initialImage != null) {
      selectedImage.value = File(initialImage.path);
      _processImage(initialImage);
    }
  }

  // ---------------------------------------------------------------------------
  // 🖼️ IMAGE PICKING LOGIC
  // ---------------------------------------------------------------------------

  Future<int> _getApiLevel() async {
    try {
      if (Platform.isAndroid) {
        return (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      }
      return 0;
    } catch (e) {
      return 33; // Fallback
    }
  }

  Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      final apiLevel = await _getApiLevel();
      final permission = apiLevel <= 32 ? Permission.storage : Permission.photos;
      final status = await permission.status;

      if (status.isDenied) {
        // Show Dialog (Using Get.dialog for cleaner code, mimicking your logic)
        final shouldRequest = await Get.defaultDialog<bool>(
          title: 'permissionRequired'.tr(),
          middleText: 'photosPermissionPrompt'.tr(),
          textCancel: 'cancel'.tr(),
          textConfirm: 'grant'.tr(),
          onConfirm: () => Get.back(result: true),
          onCancel: () => Get.back(result: false),
        );

        if (shouldRequest != true) {
          _showPermissionDeniedSnackbar();
          return false;
        }

        final newStatus = await permission.request();
        if (!newStatus.isGranted) {
          _showPermissionDeniedSnackbar();
          return false;
        }
      } else if (status.isPermanentlyDenied) {
        _showPermissionDeniedSnackbar();
        return false;
      }
    } else {
      // iOS / Other
      final status = await Permission.photos.request();
      if (!status.isGranted) {
        _showPermissionDeniedSnackbar();
        return false;
      }
    }
    return true;
  }

  void _showPermissionDeniedSnackbar() {
    if (Get.context != null) {
      ScaffoldMessenger.of(Get.context!).showSnackBar(
        SnackBar(
          content: Text('PhotosPermissionDenied'.tr()),
          action: SnackBarAction(
            label: 'openSettings'.tr(),
            onPressed: () => openAppSettings(),
          ),
        ),
      );
    }
  }

  Future<void> pickImage() async {
    if (await _requestPermission()) {
      try {
        final image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          selectedImage.value = File(image.path);
          await _processImage(image);
        }
      } catch (e) {
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('imagePickError'.tr(namedArgs: {'error': e.toString()}))),
          );
        }
      }
    }
  }

  Future<void> _processImage(XFile image) async {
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
          ? 'No Text Detected'.tr()
          : text.trim();

      if (text.isNotEmpty) {
        await translate();
      }
    } catch (e) {
      extractedText.value = 'Image Processing Error'.tr(namedArgs: {'error': e.toString()});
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

  // ---------------------------------------------------------------------------
  // 🧠 TRANSLATION LOGIC
  // ---------------------------------------------------------------------------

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

  // Language Swap Logic
  void swapLanguages() {
    final temp = selectedSourceLanguage.value;
    selectedSourceLanguage.value = selectedTargetLanguage.value;
    selectedTargetLanguage.value = temp;

    if (extractedText.value.isNotEmpty && !extractedText.value.contains('No text detected')) {
      translate();
    }
  }

  void updateSourceLanguage(String newValue) {
    selectedSourceLanguage.value = newValue;
    isFavorite.value = false;
    if (extractedText.value.isNotEmpty && !extractedText.value.contains('No text detected')) {
      translate();
    }
  }

  void updateTargetLanguage(String newValue) {
    selectedTargetLanguage.value = newValue;
    isFavorite.value = false;
    if (extractedText.value.isNotEmpty && !extractedText.value.contains('No text detected')) {
      translate();
    }
  }
}