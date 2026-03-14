import 'dart:io';
// 🔴 FIX: Alias the camera package to 'c' to avoid name collision with our class
import 'package:camera/camera.dart' as c;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:translator/translator.dart' hide Translation;
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../utils/language_utils.dart';
import 'history_controller.dart';
import '../screens/camera-ocr.dart';
import '../screens/image-ocr.dart';

class CameraController extends GetxController {
  // ---------------------------------------------------------------------------
  // 📸 CAMERA PREVIEW STATE
  // ---------------------------------------------------------------------------
  // Use 'c.' prefix for package classes
  c.CameraController? cameraController;
  var isCameraInitialized = false.obs;
  var flashMode = c.FlashMode.off.obs;
  List<c.CameraDescription> cameras = [];

  // ---------------------------------------------------------------------------
  // 📢 AD LOGIC
  // ---------------------------------------------------------------------------
  List<InterstitialAd> _interstitialAds = [];
  static const int _maxInterstitialAds = 3;
  final String _adUnitId = 'ca-app-pub-8523132132584450/7644880596';

  // ---------------------------------------------------------------------------
  // 🖼️ OCR & TRANSLATION STATE
  // ---------------------------------------------------------------------------
  final _textRecognizers = {
    'latin': TextRecognizer(script: TextRecognitionScript.latin),
    'chinese': TextRecognizer(script: TextRecognitionScript.chinese),
    'japanese': TextRecognizer(script: TextRecognitionScript.japanese),
    'korean': TextRecognizer(script: TextRecognitionScript.korean),
  };

  final _translator = GoogleTranslator();
  final _picker = ImagePicker();

  final HistoryController _historyController = Get.find<HistoryController>();

  // Reactive Variables
  var selectedSourceLanguage = 'English'.obs;
  var selectedTargetLanguage = 'Spanish'.obs;
  var extractedText = ''.obs;
  var translatedText = ''.obs;
  var isProcessing = false.obs;
  var isFavorite = false.obs;
  var selectedImage = Rxn<File>();

  @override
  void onInit() {
    super.onInit();
    _preloadInterstitialAds();
  }

  @override
  void onClose() {
    cameraController?.dispose();
    for (var recognizer in _textRecognizers.values) {
      recognizer.close();
    }
    for (var ad in _interstitialAds) {
      ad.dispose();
    }
    _interstitialAds.clear();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // 📢 AD METHODS
  // ---------------------------------------------------------------------------
  void _preloadInterstitialAds() {
    try {
      for (int i = 0; i < _maxInterstitialAds; i++) {
        _loadInterstitialAd();
      }
    } catch (e) {
      debugPrint('Preload interstitial ads error: $e');
    }
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAds.add(ad);
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial ad failed to load: $error');
        },
      ),
    );
  }

  void showAds(VoidCallback onAdClosed) {
    if (isClosed) {
      onAdClosed();
      return;
    }
    bool interstitialShown = false;

    void tryNextAd() {
      if (isClosed) {
        onAdClosed();
        return;
      }
      try {
        if (!interstitialShown && _interstitialAds.isNotEmpty) {
          interstitialShown = true;
          final ad = _interstitialAds.removeAt(0);
          FirebaseAnalytics.instance.logAdImpression(
            adPlatform: 'AdMob',
            adSource: 'interstitial',
            adUnitName: 'camera_ui_action',
          );
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitialAd();
              onAdClosed();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('Interstitial ad failed to show: $error');
              ad.dispose();
              _loadInterstitialAd();
              onAdClosed();
            },
          );
          ad.show();
        } else {
          if (!interstitialShown) _loadInterstitialAd();
          onAdClosed();
        }
      } catch (e) {
        debugPrint('Show ads error: $e');
        onAdClosed();
      }
    }

    tryNextAd();
  }

  // ---------------------------------------------------------------------------
  // 🎥 CAMERA PREVIEW LOGIC
  // ---------------------------------------------------------------------------

  Future<void> initCamera(List<c.CameraDescription> availableCameras) async {
    cameras = availableCameras;
    if (cameras.isNotEmpty) {
      await _startCamera(cameras[0]);
    }
  }

  Future<void> _startCamera(c.CameraDescription cameraDescription) async {
    // 🔴 FIX: Use c.CameraController to refer to the package class
    final camera = c.CameraController(
      cameraDescription,
      c.ResolutionPreset.high, // 🔴 FIX: Use c.ResolutionPreset
      enableAudio: false,
    );

    cameraController = camera;
    await camera.initialize();
    isCameraInitialized.value = true;
  }

  Future<void> toggleFlash() async {
    if (cameraController == null || !cameraController!.value.isInitialized) return;

    try {
      if (flashMode.value == c.FlashMode.off) { // 🔴 FIX: Use c.FlashMode
        await cameraController!.setFlashMode(c.FlashMode.torch);
        flashMode.value = c.FlashMode.torch;
      } else {
        await cameraController!.setFlashMode(c.FlashMode.off);
        flashMode.value = c.FlashMode.off;
      }

      FirebaseAnalytics.instance.logEvent(
        name: 'select_content',
        parameters: {
          'content_type': 'button',
          'item_id': 'toggle_flash',
          'value': flashMode.value == c.FlashMode.torch ? 'on' : 'off',
        },
      );
    } catch (e) {
      if(Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('flashError'.tr(namedArgs: {'error': e.toString()}))),
        );
      }
    }
  }

  Future<void> takePicture() async {
    if (cameraController == null || !cameraController!.value.isInitialized) return;
    if (cameraController!.value.isTakingPicture) return;

    if (!await _requestPermission()) return;

    try {
      final image = await cameraController!.takePicture();

      FirebaseAnalytics.instance.logEvent(
        name: 'select_content',
        parameters: {'content_type': 'button', 'item_id': 'capture_image'},
      );

      showAds(() {
        Get.to(() => CameraOcrScreen(
          cameras: cameras,
          initialImage: image,
          initialSourceLanguage: selectedSourceLanguage.value,
          initialTargetLanguage: selectedTargetLanguage.value,
        ));
      });

    } catch (e) {
      if(Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('cameraError'.tr(namedArgs: {'error': e.toString()}))),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 🧠 OCR & TRANSLATION LOGIC
  // ---------------------------------------------------------------------------

  void initializeOCR({XFile? initialImage, String? src, String? tgt}) {
    if (src != null) selectedSourceLanguage.value = src;
    if (tgt != null) selectedTargetLanguage.value = tgt;

    if (initialImage != null) {
      selectedImage.value = File(initialImage.path);
      _processImage(initialImage);
    } else {
      Future.delayed(Duration.zero, () => scanImageFromGallery());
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
                ? SnackBarAction(label: 'openSettings'.tr(), onPressed: openAppSettings)
                : null,
          ),
        );
      }
      return false;
    }
    return true;
  }

  Future<void> scanImageFromGallery() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        selectedImage.value = File(image.path);
        await _processImage(image);
      }
    } catch (e) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('cameraError'.tr(namedArgs: {'error': e.toString()}))),
        );
      }
    }
  }

  void pickImageFromGalleryAndNavigate() {
    showAds(() {
      FirebaseAnalytics.instance.logEvent(
        name: 'select_content',
        parameters: {'content_type': 'button', 'item_id': 'insert_image'},
      );
      Get.to(() => const ImageOcrScreen());
    });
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

      extractedText.value = text.isEmpty ? 'noTextDetected'.tr() : text.trim();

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

    FirebaseAnalytics.instance.logEvent(
      name: 'select_content',
      parameters: {'content_type': 'button', 'item_id': 'swap_languages'},
    );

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