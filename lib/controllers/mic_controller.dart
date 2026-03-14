import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../screens/camera-ui.dart';

class MicController extends GetxController {
  final SpeechToText _speech = SpeechToText();

  var isListening = false.obs;
  var transcribedText = ''.obs;
  var speechInitialized = false.obs;

  // ---------------------------------------------------------------------------
  // 📢 AD LOGIC
  // ---------------------------------------------------------------------------
  List<InterstitialAd> _interstitialAds = [];
  static const int _maxInterstitialAds = 3;
  final String _adUnitId = 'ca-app-pub-8523132132584450/7644880596';

  @override
  void onInit() {
    super.onInit();
    _preloadInterstitialAds();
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
            adUnitName: 'home_mic_speak_action',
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
          if (!interstitialShown) _loadInterstitialAd();
          onAdClosed();
        }
      } catch (e) {
        onAdClosed();
      }
    }
    tryNextAd();
  }

  // ---------------------------------------------------------------------------
  // 🎤 SPEECH LOGIC
  // ---------------------------------------------------------------------------
  final Map<String, String> _speechLocaleMap = {
    'Afrikaans': 'af_ZA', 'Amharic': 'am_ET', 'Arabic': 'ar_SA', 'Assamese': 'as_IN',
    'Azerbaijani': 'az_AZ', 'Belarusian': 'be_BY', 'Bulgarian': 'bg_BG', 'Bengali': 'bn_IN',
    'Bosnian': 'bs_BA', 'Catalan': 'ca_ES', 'Czech': 'cs_CZ', 'Welsh': 'cy_GB',
    'Danish': 'da_DK', 'German': 'de_DE', 'Greek': 'el_GR', 'English': 'en_US',
    'Esperanto': 'eo', 'Spanish': 'es_ES', 'Estonian': 'et_EE', 'Basque': 'eu_ES',
    'Persian': 'fa_IR', 'Dari': 'fa_AF', 'Finnish': 'fi_FI', 'French': 'fr_FR',
    'Irish': 'ga_IE', 'Galician': 'gl_ES', 'Gujarati': 'gu_IN', 'Hausa': 'ha_NG',
    'Hebrew': 'he_IL', 'Hindi': 'hi_IN', 'Croatian': 'hr_HR', 'Hungarian': 'hu_HU',
    'Armenian': 'hy_AM', 'Indonesian': 'id_ID', 'Igbo': 'ig_NG', 'Icelandic': 'is_IS',
    'Italian': 'it_IT', 'Japanese': 'ja_JP', 'Georgian': 'ka_GE', 'Kazakh': 'kk_KZ',
    'Khmer': 'km_KH', 'Kannada': 'kn_IN', 'Korean': 'ko_KR', 'Kurdish': 'ku_TR',
    'Kyrgyz': 'ky_KG', 'Lao': 'lo_LA', 'Lithuanian': 'lt_LT', 'Latvian': 'lv_LV',
    'Macedonian': 'mk_MK', 'Malayalam': 'ml_IN', 'Mongolian': 'mn_MN', 'Marathi': 'mr_IN',
    'Malay': 'ms_MY', 'Maltese': 'mt_MT', 'Burmese': 'my_MM', 'Nepali': 'ne_NP',
    'Dutch': 'nl_NL', 'Norwegian': 'no_NO', 'Odia': 'or_IN', 'Punjabi': 'pa_IN',
    'Polish': 'pl_PL', 'Pashto': 'ps_AF', 'Portuguese': 'pt_PT', 'Romanian': 'ro_RO',
    'Russian': 'ru_RU', 'Sindhi': 'sd_PK', 'Sinhala': 'si_LK', 'Slovak': 'sk_SK',
    'Slovenian': 'sl_SI', 'Somali': 'so_SO', 'Albanian': 'sq_AL', 'Serbian': 'sr_RS',
    'Swahili': 'sw_KE', 'Swedish': 'sv_SE', 'Tamil': 'ta_IN', 'Telugu': 'te_IN',
    'Thai': 'th_TH', 'Tagalog': 'tl_PH', 'Turkish': 'tr_TR', 'Ukrainian': 'uk_UA',
    'Urdu': 'ur_PK', 'Uzbek': 'uz_UZ', 'Vietnamese': 'vi_VN', 'Xhosa': 'xh_ZA',
    'Yiddish': 'yi', 'Yoruba': 'yo_NG', 'Zulu': 'zu_ZA', 'Breton': 'br_FR',
    'Corsican': 'co_FR', 'Dzongkha': 'dz_BT', 'Fula': 'ff_SN', 'Faroese': 'fo_FO',
    'Javanese': 'jv_ID', 'Kalaallisut': 'kl_GL', 'Samoan': 'sm_WS', 'Shona': 'sn_ZW',
    'Sundanese': 'su_ID', 'Tigrinya': 'ti_ER', 'Tongan': 'to_TO', 'Uyghur': 'ug_CN',
    'Volapük': 'vo', 'Wolof': 'wo_SN',
  };

  void initializeSpeech(String sourceLanguage) async {
    bool hasPermission = await _requestMicrophonePermission();
    if (!hasPermission) {
      Get.back();
      return;
    }

    bool available = await _speech.initialize(
      onStatus: (status) {
        isListening.value = status == 'listening';
        if (status == 'done' || status == 'notListening') {
          isListening.value = false;
        }
      },
      onError: (error) {
        isListening.value = false;
        transcribedText.value = 'Speech recognition error'.tr();
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('SpeechRecognitionError'.tr())),
          );
        }
      },
    );

    speechInitialized.value = available;
    if (available) {
      startListening(sourceLanguage);
    }
  }

  Future<bool> _requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Text('MicrophonePermissionDenied'.tr()),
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

  void startListening(String sourceLanguage) async {
    if (speechInitialized.value && !isListening.value) {
      String localeId = _speechLocaleMap[sourceLanguage] ?? 'en_US';
      List<LocaleName> availableLocales = await _speech.locales();
      bool isLocaleSupported = availableLocales.any((locale) => locale.localeId == localeId);

      if (!isLocaleSupported) {
        localeId = 'en_US';
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('SpeechLanguageNotSupported'.tr())),
          );
        }
      }

      _speech.listen(
        onResult: (result) {
          transcribedText.value = result.recognizedWords;
        },
        localeId: localeId,
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      );
      isListening.value = true;
    }
  }

  void stopListening() {
    if (isListening.value) {
      _speech.stop();
      isListening.value = false;
    }
  }

  void navigateBackWithResult() {
    showAds(() {
      Get.back(result: {'transcribedText': transcribedText.value});
    });
  }

  // ---------------------------------------------------------------------------
  // 📸 CAMERA PERMISSION & NAVIGATION LOGIC (Added to match your original)
  // ---------------------------------------------------------------------------
  Future<void> handleCameraNavigation() async {
    // 1. Show Ad First
    showAds(() async {
      // 2. Check Permission Logic (Copied from your original file)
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
        return;
      }

      // 3. Navigate if granted
      try {
        final cameras = await availableCameras();
        FirebaseAnalytics.instance.logEvent(
          name: 'select_content',
          parameters: {'content_type': 'nav_icon', 'item_id': 'camera'},
        );
        Get.offAll(() => CameraUIScreen(cameras: cameras));
      } catch (e) {
        debugPrint('Camera error: $e');
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('CameraError'.tr())),
          );
        }
      }
    });
  }

  @override
  void onClose() {
    _speech.stop();
    for (var ad in _interstitialAds) {
      ad.dispose();
    }
    _interstitialAds.clear();
    super.onClose();
  }
}