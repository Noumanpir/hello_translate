import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb, kDebugMode
import 'package:camera/camera.dart';

import '../utils/language_utils.dart';
import '../screens/camera-ui.dart';

class VoiceNotesController extends GetxController with GetTickerProviderStateMixin {
  // Speech Logic
  final stt.SpeechToText _speech = stt.SpeechToText();
  var isListening = false.obs;
  var soundLevel = 0.0.obs;

  // Text Data
  var currentText = ''.obs;
  var textSegments = <Map<String, dynamic>>[].obs;
  var selectedLanguage = 'English'.obs;

  // Timer Logic
  Timer? _timer;
  var elapsed = Duration.zero.obs;
  int? _currentSegmentIndex;

  // Animations
  late AnimationController waveController;
  late Animation<double> waveAnimation;
  late AnimationController iconSizeController;
  late Animation<double> iconSizeAnimation;

  // Ads
  List<InterstitialAd> _interstitialAds = [];
  static const int _maxInterstitialAds = 3;
  NativeAd? nativeAd;
  var isNativeAdLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    FirebaseAnalytics.instance.logScreenView(screenName: 'SpeakNameScreen');

    // Init Animations
    waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: waveController, curve: Curves.easeInOutSine),
    );

    iconSizeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    iconSizeAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: iconSizeController, curve: Curves.easeInOut),
    );

    // Init Logic
    if (!kIsWeb) {
      _preloadInterstitialAds();
      _loadNativeAd();
    }
    _initializeSpeech();

    // Set initial language from context if possible
    if (Get.context != null) {
      selectedLanguage.value = LanguageUtils.getLanguageFromCode(Get.locale?.languageCode ?? 'en');
    }
  }

  @override
  void onClose() {
    waveController.dispose();
    iconSizeController.dispose();
    _timer?.cancel();
    _speech.stop();
    for (var ad in _interstitialAds) ad.dispose();
    nativeAd?.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // 📢 AD LOGIC
  // ---------------------------------------------------------------------------

  void _loadNativeAd() {
    if (kIsWeb) return;
    nativeAd?.dispose();
    nativeAd = null;
    isNativeAdLoaded.value = false;

    const String adUnitId = kDebugMode
        ? 'ca-app-pub-8523132132584450/4686559588'
        : 'ca-app-pub-8523132132584450/4686559588';

    nativeAd = NativeAd(
      adUnitId: adUnitId,
      factoryId: 'listTileMedium',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAdLoaded.value = true;
          FirebaseAnalytics.instance.logAdImpression(
            adPlatform: 'AdMob',
            adSource: 'native',
            adUnitName: 'native_ad_$adUnitId',
          );
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          nativeAd = null;
          isNativeAdLoaded.value = false;
        },
      ),
    )..load();
  }

  void _preloadInterstitialAds() {
    try {
      for (int i = _interstitialAds.length; i < _maxInterstitialAds; i++) {
        _loadInterstitialAd();
      }
    } catch (e) {
      debugPrint('Preload interstitial ads error: $e');
    }
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: kDebugMode
          ? 'ca-app-pub-8523132132584450/7644880596'
          : 'ca-app-pub-8523132132584450/7644880596',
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
    if (isClosed || kIsWeb) {
      onAdClosed();
      return;
    }

    try {
      if (_interstitialAds.isNotEmpty) {
        final ad = _interstitialAds.removeAt(0);
        FirebaseAnalytics.instance.logAdImpression(
          adPlatform: 'AdMob',
          adSource: 'interstitial',
          adUnitName: 'speak_name_action',
        );
        ad.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _loadInterstitialAd();
            onAdClosed();
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _loadInterstitialAd();
            onAdClosed();
          },
        );
        ad.show();
      } else {
        _loadInterstitialAd();
        onAdClosed();
      }
    } catch (e) {
      onAdClosed();
    }
  }

  // ---------------------------------------------------------------------------
  // 🎤 SPEECH LOGIC
  // ---------------------------------------------------------------------------

  Future<void> _initializeSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        isListening.value = status == 'listening';
        if (!isListening.value) {
          pauseListening();
        }
      },
      onError: (error) {
        isListening.value = false;
        soundLevel.value = 0.0;
        waveController.stop();
        _timer?.cancel();
      },
    );
  }

  Future<bool> _requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  void startListening({int? resumeSegmentIndex}) async {
    if (await _requestMicrophonePermission()) {
      isListening.value = true;
      _currentSegmentIndex = resumeSegmentIndex;
      currentText.value = '';

      waveController.forward();

      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        elapsed.value += const Duration(seconds: 1);
      });

      await _speech.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) {
            if (result.finalResult) {
              if (_currentSegmentIndex != null) {
                var segment = textSegments[_currentSegmentIndex!];
                segment['text'] = result.recognizedWords;
                textSegments[_currentSegmentIndex!] = segment; // Trigger update
                _currentSegmentIndex = null;
              } else {
                textSegments.add({
                  'text': result.recognizedWords,
                  'timestamp': elapsed.value,
                });
              }
              currentText.value = '';
            } else {
              currentText.value = result.recognizedWords;
            }
          }
        },
        onSoundLevelChange: (level) {
          soundLevel.value = level.clamp(0.0, 10.0);
        },
        localeId: LanguageUtils.getLocaleCode(selectedLanguage.value),
        partialResults: true,
      );
    }
  }

  void pauseListening() {
    if (!isListening.value) return;

    isListening.value = false;
    soundLevel.value = 0.0;
    _currentSegmentIndex = null;

    waveController.stop();
    _timer?.cancel();
    _speech.stop();
  }

  void clearTextAndReset() {
    currentText.value = '';
    textSegments.clear();
    elapsed.value = Duration.zero;
    soundLevel.value = 0.0;
    isListening.value = false;
    _currentSegmentIndex = null;

    _timer?.cancel();
    waveController.stop();
    _speech.stop();

    iconSizeController.forward().then((value) => iconSizeController.reverse());
  }

  void copyTextToClipboard() {
    final textToCopy = textSegments.map((segment) => segment['text']).join(' ') +
        (currentText.value.isNotEmpty ? ' ${currentText.value}' : '');

    if (textToCopy.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: textToCopy));
      FirebaseAnalytics.instance.logEvent(
        name: 'select_content',
        parameters: {'content_type': 'button', 'item_id': 'copy_text'},
      );
    }
  }

  void updateLanguage(String newLanguage) {
    selectedLanguage.value = newLanguage;
    if (Get.context != null) {
      Get.context!.setLocale(Locale(LanguageUtils.getLocaleCode(newLanguage)));
    }
  }

  // Camera Action Logic (Strictly preserved)
  Future<void> openCamera() async {
    if (await Permission.camera.request().isGranted) {
      try {
        final cameras = await availableCameras();
        showAds(() {
          FirebaseAnalytics.instance.logEvent(
            name: 'select_content',
            parameters: {'content_type': 'nav_icon', 'item_id': 'camera'},
          );
          Get.offAll(() => CameraUIScreen(cameras: cameras));
        });
      } catch (e) {
        debugPrint('Camera error: $e');
      }
    }
  }
}