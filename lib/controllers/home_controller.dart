import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:get/get.dart' hide Trans;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';

import '../utils/language_utils.dart';
import 'history_controller.dart';

// Screens for navigation
import '../screens/text_translation.dart';
import '../screens/image-ocr.dart';
import '../screens/camera-ocr.dart';
import '../screens/camera-ui.dart';
import '../screens/HomeMicSpeakScreen.dart';
import '../screens/pdf_translator_screen.dart';
import '../screens/conversation_screen.dart';
import '../screens/voice_notes_screen.dart';

class HomeController extends GetxController {
  // Dependencies
  final HistoryController historyController = Get.find<HistoryController>();
  final _picker = ImagePicker();

  // State Variables
  var sourceLanguage = 'English'.obs;
  var targetLanguage = 'Spanish'.obs;
  var offlineMode = false.obs;

  // Timer for debouncing history clear
  Timer? _debounceTimer;

  // ---------------------------------------------------------------------------
  // 📢 AD LOGIC
  // ---------------------------------------------------------------------------
  List<InterstitialAd> _interstitialAds = [];
  static const int _maxInterstitialAds = 3;
  RewardedAd? _rewardedAd;

  // Ad Unit IDs
  final String _interstitialAdUnitId = 'ca-app-pub-8523132132584450/7644880596';
  final String _rewardedAdUnitId = 'ca-app-pub-8523132132584450/3702459053';
  final String nativeAdUnitId = 'ca-app-pub-8523132132584450/4686559588'; // For UI usage

  @override
  void onInit() {
    super.onInit();
    FirebaseAnalytics.instance.logScreenView(screenName: 'TranslateHomePage');
    _loadSavedLanguage();
    if (!kIsWeb) {
      _preloadInterstitialAds();
      _loadRewardedAd();
    }
    // History is auto-loaded by HistoryController
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    for (var ad in _interstitialAds) ad.dispose();
    _rewardedAd?.dispose();
    super.onClose();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('selected_language') ?? 'English';
    sourceLanguage.value = saved;
    if (Get.context != null) {
      await Get.context!.setLocale(LanguageUtils.getLocale(saved));
    }
  }

  // ---------------------------------------------------------------------------
  // 📢 AD METHODS
  // ---------------------------------------------------------------------------

  void _preloadInterstitialAds() {
    try {
      for (int i = _interstitialAds.length; i < _maxInterstitialAds; i++) {
        InterstitialAd.load(
          adUnitId: _interstitialAdUnitId,
          request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (ad) => _interstitialAds.add(ad),
            onAdFailedToLoad: (err) => debugPrint('Interstitial failed: $err'),
          ),
        );
      }
    } catch (e) {
      debugPrint('Preload error: $e');
    }
  }

  void showInterstitialAds(VoidCallback onAdClosed) {
    if (kIsWeb || offlineMode.value) {
      onAdClosed();
      return;
    }
    try {
      if (_interstitialAds.isNotEmpty) {
        final ad = _interstitialAds.removeAt(0);
        FirebaseAnalytics.instance.logAdImpression(
            adPlatform: 'AdMob', adSource: 'interstitial', adUnitName: 'home_screen_action'
        );
        ad.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _preloadInterstitialAds();
            onAdClosed();
          },
          onAdFailedToShowFullScreenContent: (ad, err) {
            ad.dispose();
            _preloadInterstitialAds();
            onAdClosed();
          },
        );
        ad.show();
      } else {
        _preloadInterstitialAds();
        onAdClosed();
      }
    } catch (e) {
      onAdClosed();
    }
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (err) {
          debugPrint('Rewarded failed: $err');
          _rewardedAd = null;
        },
      ),
    );
  }

  void showRewardedAd(VoidCallback onAdClosed) {
    if (kIsWeb || offlineMode.value || _rewardedAd == null) {
      onAdClosed();
      return;
    }
    try {
      FirebaseAnalytics.instance.logAdImpression(
          adPlatform: 'AdMob', adSource: 'rewarded', adUnitName: 'offline_mode_rewarded_ad'
      );
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          _loadRewardedAd();
          onAdClosed();
        },
        onAdFailedToShowFullScreenContent: (ad, err) {
          ad.dispose();
          _rewardedAd = null;
          _loadRewardedAd();
          onAdClosed();
        },
      );
      _rewardedAd!.show(onUserEarnedReward: (ad, reward) {});
    } catch (e) {
      onAdClosed();
    }
  }

  // ---------------------------------------------------------------------------
  // 🧭 NAVIGATION & PERMISSIONS
  // ---------------------------------------------------------------------------

  void swapLanguages() {
    final temp = sourceLanguage.value;
    sourceLanguage.value = targetLanguage.value;
    targetLanguage.value = temp;
  }

  void updateSourceLanguage(String newLang) {
    showInterstitialAds(() => sourceLanguage.value = newLang);
  }

  void updateTargetLanguage(String newLang) {
    showInterstitialAds(() => targetLanguage.value = newLang);
  }

  void toggleOfflineMode() {
    offlineMode.value = !offlineMode.value;
  }

  void clearHistoryDebounced() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      await historyController.clearHistory();
    });
  }

  // Navigation Methods
  void openTextTranslation() async {
    final result = await Get.to(() => TextTranslationScreen(
      initialSourceLanguage: sourceLanguage.value,
      initialTargetLanguage: targetLanguage.value,
      offlineMode: offlineMode.value,
    ));

    if (result != null) {
      if (result['sourceLanguage'] != null) sourceLanguage.value = result['sourceLanguage'];
      if (result['targetLanguage'] != null) targetLanguage.value = result['targetLanguage'];
      // History is auto-refreshed via reactive binding, no need to reload
    }
  }

  void openPdfTranslator() {
    Get.to(() => const PdfTranslatorScreen());
    // History is auto-refreshed via reactive binding when saveTranslation is called
  }

  Future<void> openImagePicker() async {
    if (await _requestPermission(Permission.photos)) {
      try {
        final image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          showInterstitialAds(() {
            Get.to(() => ImageOcrScreen(
              initialImage: image,
              initialSourceLanguage: sourceLanguage.value,
              initialTargetLanguage: targetLanguage.value,
            ));
            // History is auto-refreshed via reactive binding
          });
        }
      } catch (e) {
        debugPrint('Image picker error: $e');
      }
    }
  }

  Future<void> openCameraOcr() async {
    if (await _requestPermission(Permission.camera)) {
      try {
        final cameras = await availableCameras();
        showInterstitialAds(() {
          Get.to(() => CameraOcrScreen(
            cameras: cameras,
            initialSourceLanguage: sourceLanguage.value,
            initialTargetLanguage: targetLanguage.value,
          ));
          // History is auto-refreshed via reactive binding
        });
      } catch (e) {
        debugPrint('Camera error: $e');
      }
    }
  }

  Future<void> openMicScreen() async {
    if (await _requestPermission(Permission.microphone)) {
      showInterstitialAds(() async {
        final result = await Get.to(() => HomeMicSpeakScreen(
          sourceLanguage: sourceLanguage.value,
          targetLanguage: targetLanguage.value,
        ));

        if (result != null && result['transcribedText'] != null) {
          debugPrint('Transcribed text: ${result['transcribedText']}');
          // History is auto-refreshed via reactive binding
        }
      });
    }
  }

  // Bottom Nav Methods
  Future<void> openCameraUI() async {
    if (await _requestPermission(Permission.camera)) {
      try {
        final cameras = await availableCameras();
        showInterstitialAds(() {
          Get.offAll(() => CameraUIScreen(cameras: cameras));
          FirebaseAnalytics.instance.logEvent(name: 'select_content', parameters: {'content_type': 'nav_icon', 'item_id': 'camera'});
        });
      } catch (e) { debugPrint('Camera error: $e'); }
    }
  }

  void openUsers() {
    showInterstitialAds(() {
      Get.offAll(() => const LanguageSwitcherPage());
      FirebaseAnalytics.instance.logEvent(name: 'select_content', parameters: {'content_type': 'nav_icon', 'item_id': 'face_to_face'});
    });
  }

  void openEdit() {
    showInterstitialAds(() {
      Get.offAll(() => const SpeakNameScreen());
      FirebaseAnalytics.instance.logEvent(name: 'select_content', parameters: {'content_type': 'nav_icon', 'item_id': 'speak'});
    });
  }

  Future<bool> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (!status.isGranted) {
      if (status.isPermanentlyDenied) {
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(
              content: Text('Please enable ${permission.toString().split('.').last} permission in settings'.tr()),
              action: SnackBarAction(label: 'Settings'.tr(), onPressed: openAppSettings),
            ),
          );
        }
      }
      return false;
    }
    return true;
  }
}