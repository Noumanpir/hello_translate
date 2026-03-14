import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:speech_to_text/speech_to_text.dart';
import 'package:translator/translator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:easy_localization/easy_localization.dart';

class VoiceController extends GetxController {
  // Services
  final SpeechToText _speech = SpeechToText();
  final GoogleTranslator _translator = GoogleTranslator();
  final FlutterTts _flutterTts = FlutterTts();

  // State Variables
  var isListening = false.obs;
  var isSpeaking = false.obs;

  var speaker1Text = ''.obs;
  var speaker2Text = ''.obs;
  var speaker1TranslatedText = ''.obs;
  var speaker2TranslatedText = ''.obs;

  var speaker1Language = 'ur'.obs;
  var speaker2Language = 'en'.obs;

  var activeListeningLocaleId = RxnString(); // Nullable

  // Animation Scales
  var micScale1 = 1.0.obs;
  var micScale2 = 1.0.obs;

  // Timers
  Timer? _silenceTimer;

  // ---------------------------------------------------------------------------
  // 📢 AD LOGIC
  // ---------------------------------------------------------------------------
  final List<InterstitialAd> _interstitialAds = [];
  static const int _maxInterstitialAds = 3;
  NativeAd? nativeAd;
  var isNativeAdLoaded = false.obs;

  // ---------------------------------------------------------------------------
  // 🗺️ DATA MAPS
  // ---------------------------------------------------------------------------
  final Map<String, String> languages = {
    'af': 'Afrikaans', 'sq': 'Albanian', 'am': 'Amharic', 'ar': 'Arabic',
    'hy': 'Armenian', 'as': 'Assamese', 'az': 'Azerbaijani', 'eu': 'Basque',
    'be': 'Belarusian', 'bn': 'Bengali', 'bs': 'Bosnian', 'br': 'Breton',
    'bg': 'Bulgarian', 'my': 'Burmese', 'ca': 'Catalan', 'zh_cn': 'Chinese (Simplified)',
    'zh_tw': 'Chinese (Traditional)', 'co': 'Corsican', 'hr': 'Croatian',
    'cs': 'Czech', 'da': 'Danish', 'fa_af': 'Dari', 'nl': 'Dutch',
    'en': 'English', 'eo': 'Esperanto', 'et': 'Estonian', 'fo': 'Faroese',
    'fi': 'Finnish', 'fr': 'French', 'ff': 'Fula', 'gl': 'Galician',
    'ka': 'Georgian', 'de': 'German', 'el': 'Greek', 'gu': 'Gujarati',
    'ha': 'Hausa', 'he': 'Hebrew', 'hi': 'Hindi', 'hu': 'Hungarian',
    'is': 'Icelandic', 'ig': 'Igbo', 'id': 'Indonesian', 'ga': 'Irish',
    'it': 'Italian', 'ja': 'Japanese', 'jv': 'Javanese', 'kl': 'Kalaallisut',
    'kn': 'Kannada', 'kk': 'Kazakh', 'km': 'Khmer', 'ko': 'Korean',
    'ku': 'Kurdish', 'ky': 'Kyrgyz', 'lo': 'Lao', 'lv': 'Latvian',
    'lt': 'Lithuanian', 'mk': 'Macedonian', 'ms': 'Malay', 'ml': 'Malayalam',
    'mt': 'Maltese', 'mr': 'Marathi', 'mn': 'Mongolian', 'ne': 'Nepali',
    'no': 'Norwegian', 'or': 'Odia', 'ps': 'Pashto', 'fa': 'Persian',
    'pl': 'Polish', 'pt': 'Portuguese', 'pa': 'Punjabi', 'ro': 'Romanian',
    'ru': 'Russian', 'sm': 'Samoan', 'sr': 'Serbian', 'sn': 'Shona',
    'sd': 'Sindhi', 'si': 'Sinhala', 'sk': 'Slovak', 'sl': 'Slovenian',
    'so': 'Somali', 'es': 'Spanish', 'su': 'Sundanese', 'sw': 'Swahili',
    'sv': 'Swedish', 'tl': 'Tagalog', 'ta': 'Tamil', 'te': 'Telugu',
    'th': 'Thai', 'ti': 'Tigrinya', 'to': 'Tongan', 'tr': 'Turkish',
    'uk': 'Ukrainian', 'ur': 'Urdu', 'uz': 'Uzbek', 'vi': 'Vietnamese',
    'vo': 'Volapük', 'cy': 'Welsh', 'wo': 'Wolof', 'xh': 'Xhosa',
    'yi': 'Yiddish', 'yo': 'Yoruba', 'zu': 'Zulu',
  };

  @override
  void onInit() {
    super.onInit();
    _requestPermissions();
    _initSpeech();
    _initTts();
    _preloadInterstitialAds();
    _loadNativeAd();
  }

  @override
  void onClose() {
    _speech.stop();
    _flutterTts.stop();
    _silenceTimer?.cancel();
    for (var ad in _interstitialAds) ad.dispose();
    _interstitialAds.clear();
    nativeAd?.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // 🟢 INIT LOGIC
  // ---------------------------------------------------------------------------

  Future<void> _requestPermissions() async {
    if (await Permission.microphone.request().isDenied) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('MicPermissionDenied'.tr())),
        );
      }
    }
  }

  Future<void> _initSpeech() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
            activeListeningLocaleId.value = null;
            micScale1.value = 1.0;
            micScale2.value = 1.0;
            _silenceTimer?.cancel();
          }
        },
        onError: (error) {
          debugPrint('Speech recognition error: $error');
          if (Get.context != null) {
            ScaffoldMessenger.of(Get.context!).showSnackBar(
              SnackBar(content: Text('SpeechRecognitionError'.tr())),
            );
          }
          isListening.value = false;
          speaker1Text.value = '';
          speaker2Text.value = '';
          activeListeningLocaleId.value = null;
          micScale1.value = 1.0;
          micScale2.value = 1.0;
          _silenceTimer?.cancel();
        },
      );
      if (!available && Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('SpeechNotAvailable'.tr())),
        );
      }
    } catch (e) {
      debugPrint('Error initializing speech: $e');
    }
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      _flutterTts.setCompletionHandler(() {
        isSpeaking.value = false;
      });
    } catch (e) {
      debugPrint('Error initializing TTS: $e');
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('TTSInitError'.tr())),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 🎤 LISTENING & SPEAKING LOGIC
  // ---------------------------------------------------------------------------

  void toggleListening(bool isSpeaker1) async {
    if (isListening.value) {
      await _speech.stop();
      isListening.value = false;
      activeListeningLocaleId.value = null;
      micScale1.value = 1.0;
      micScale2.value = 1.0;
      _silenceTimer?.cancel();
    } else if (!isSpeaking.value) {
      // 🔴 FIX: Using public method name here (no underscore)
      final String localeToListen = getLocaleForLanguage(
        isSpeaker1 ? speaker1Language.value : speaker2Language.value,
      );

      isListening.value = true;
      activeListeningLocaleId.value = localeToListen;

      if (isSpeaker1) {
        speaker1Text.value = '';
        speaker2TranslatedText.value = '';
        micScale1.value = 1.2;
      } else {
        speaker2Text.value = '';
        speaker1TranslatedText.value = '';
        micScale2.value = 1.2;
      }

      try {
        await _speech.listen(
          onResult: (result) async {
            if (isSpeaker1) {
              speaker1Text.value = result.recognizedWords;
            } else {
              speaker2Text.value = result.recognizedWords;
            }

            _silenceTimer?.cancel();

            if (result.recognizedWords.isNotEmpty) {
              _silenceTimer = Timer(const Duration(seconds: 3), () {
                if (isListening.value) {
                  _speech.stop();
                  isListening.value = false;
                  activeListeningLocaleId.value = null;
                  micScale1.value = 1.0;
                  micScale2.value = 1.0;
                  _translateAndSpeak(isSpeaker1);
                }
              });
            }
            if (result.finalResult) {
              _silenceTimer?.cancel();
              isListening.value = false;
              activeListeningLocaleId.value = null;
              micScale1.value = 1.0;
              micScale2.value = 1.0;
              await _translateAndSpeak(isSpeaker1);
            }
          },
          localeId: localeToListen,
        );
      } catch (e) {
        debugPrint('Error starting speech recognition: $e');
        isListening.value = false;
        activeListeningLocaleId.value = null;
        micScale1.value = 1.0;
        micScale2.value = 1.0;
        if (Get.context != null) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            SnackBar(content: Text('SpeechRecognitionError'.tr())),
          );
        }
      }
    }
  }

  Future<void> _translateAndSpeak(bool speakingSpeakerIs1) async {
    String textToTranslate;
    String fromLanguage;
    String toLanguage;

    if (speakingSpeakerIs1) {
      if (speaker1Text.value.isEmpty) return;
      textToTranslate = speaker1Text.value;
      fromLanguage = speaker1Language.value;
      toLanguage = speaker2Language.value;
    } else {
      if (speaker2Text.value.isEmpty) return;
      textToTranslate = speaker2Text.value;
      fromLanguage = speaker2Language.value;
      toLanguage = speaker1Language.value;
    }

    try {
      final translation = await _translator.translate(
        textToTranslate,
        from: fromLanguage,
        to: toLanguage,
      );

      if (speakingSpeakerIs1) {
        speaker2TranslatedText.value = translation.text;
      } else {
        speaker1TranslatedText.value = translation.text;
      }
      isSpeaking.value = true;

      await _flutterTts.setLanguage(toLanguage);
      await _flutterTts.speak(translation.text);
    } catch (e) {
      debugPrint('Translation error: $e');
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(content: Text('TranslationError'.tr())),
        );
      }

      if (speakingSpeakerIs1) {
        speaker2TranslatedText.value = '';
      } else {
        speaker1TranslatedText.value = '';
      }
      isSpeaking.value = false;
    }
  }

  void swapLanguages() {
    final temp = speaker1Language.value;
    speaker1Language.value = speaker2Language.value;
    speaker2Language.value = temp;

    speaker1Text.value = '';
    speaker2Text.value = '';
    speaker1TranslatedText.value = '';
    speaker2TranslatedText.value = '';
  }

  // 🔴 FIX: Changed from private (_) to public method
  String getLocaleForLanguage(String langCode) {
    final localeMap = {
      'af': 'af-ZA', 'sq': 'sq-AL', 'am': 'am-ET', 'ar': 'ar-SA',
      'hy': 'hy-AM', 'as': 'as-IN', 'az': 'az-AZ', 'eu': 'eu-ES',
      'be': 'be-BY', 'bn': 'bn-BD', 'bs': 'bs-BA', 'br': 'br-FR',
      'bg': 'bg-BG', 'my': 'my-MM', 'ca': 'ca-ES', 'zh_cn': 'zh-CN',
      'zh_tw': 'zh-TW', 'co': 'co-FR', 'hr': 'hr-HR', 'cs': 'cs-CZ',
      'da': 'da-DK', 'fa_af': 'fa-AF', 'nl': 'nl-NL', 'en': 'en-US',
      'eo': 'eo-001', 'et': 'et-EE', 'fo': 'fo-FO', 'fi': 'fi-FI',
      'fr': 'fr-FR', 'ff': 'ff-SN', 'gl': 'gl-ES', 'ka': 'ka-GE',
      'de': 'de-DE', 'el': 'el-GR', 'gu': 'gu-IN', 'ha': 'ha-NG',
      'he': 'he-IL', 'hi': 'hi-IN', 'hu': 'hu-HU', 'is': 'is-IS',
      'ig': 'ig-NG', 'id': 'id-ID', 'ga': 'ga-IE', 'it': 'it-IT',
      'ja': 'ja-JP', 'jv': 'jv-ID', 'kl': 'kl-GL', 'kn': 'kn-IN',
      'kk': 'kk-KZ', 'km': 'km-KH', 'ko': 'ko-KR', 'ku': 'ku-IQ',
      'ky': 'ky-KG', 'lo': 'lo-LA', 'lv': 'lv-LV', 'lt': 'lt-LT',
      'mk': 'mk-MK', 'ms': 'ms-MY', 'ml': 'ml-IN', 'mt': 'mt-MT',
      'mr': 'mr-IN', 'mn': 'mn-MN', 'ne': 'ne-NP', 'no': 'no-NO',
      'or': 'or-IN', 'ps': 'ps-AF', 'fa': 'fa-IR', 'pl': 'pl-PL',
      'pt': 'pt-PT', 'pa': 'pa-IN', 'ro': 'ro-RO', 'ru': 'ru-RU',
      'sm': 'sm-WS', 'sr': 'sr-RS', 'sn': 'sn-ZW', 'sd': 'sd-PK',
      'si': 'si-LK', 'sk': 'sk-SK', 'sl': 'sl-SI', 'so': 'so-SO',
      'es': 'es-ES', 'su': 'su-ID', 'sw': 'sw-TZ', 'sv': 'sv-SE',
      'tl': 'tl-PH', 'ta': 'ta-IN', 'te': 'te-IN', 'th': 'th-TH',
      'ti': 'ti-ER', 'to': 'to-TO', 'tr': 'tr-TR', 'uk': 'uk-UA',
      'ur': 'ur-PK', 'uz': 'uz-UZ', 'vi': 'vi-VN', 'vo': 'vo-001',
      'cy': 'cy-GB', 'wo': 'wo-SN', 'xh': 'xh-ZA', 'yi': 'yi-001',
      'yo': 'yo-NG', 'zu': 'zu-ZA',
    };
    return localeMap[langCode] ?? 'en-US';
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
      adUnitId: 'ca-app-pub-8523132132584450/7644880596',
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

  void _loadNativeAd() {
    nativeAd = NativeAd(
      adUnitId: 'ca-app-pub-8523132132584450/4686559588',
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: Colors.white,
        cornerRadius: 10.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: const Color(0xFF4A90E2),
          style: NativeTemplateFontStyle.bold,
          size: 16.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 16.0,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAdLoaded.value = true;
          FirebaseAnalytics.instance.logAdImpression(
            adPlatform: 'AdMob',
            adSource: 'native',
            adUnitName: 'language_switcher_native',
          );
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          isNativeAdLoaded.value = false;
          nativeAd = null;
          Future.delayed(const Duration(seconds: 5), () {
            if (!isClosed && !isNativeAdLoaded.value) _loadNativeAd();
          });
        },
      ),
    );
    nativeAd!.load();
  }

  void showAds(VoidCallback onAdClosed) {
    if (isClosed) {
      onAdClosed();
      return;
    }

    try {
      if (_interstitialAds.isNotEmpty) {
        final ad = _interstitialAds.removeAt(0);
        FirebaseAnalytics.instance.logAdImpression(
          adPlatform: 'AdMob',
          adSource: 'interstitial',
          adUnitName: 'language_switcher_action',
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
      debugPrint('Show ads error: $e');
      onAdClosed();
    }
  }
}