// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart'; // for kIsWeb
// import 'package:get/get.dart' hide Trans; // Hide Trans to avoid conflict
// import 'package:google_mobile_ads/google_mobile_ads.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:firebase_analytics/firebase_analytics.dart';
//
// import '../utils/language_utils.dart';
// import '../screens/OnboardingScreen.dart';
//
// class InitialLanguageController extends GetxController {
//   // State Variables
//   var selectedLanguage = 'English'.obs;
//   var isLoading = false.obs;
//   var isNativeAdLoaded = false.obs;
//   NativeAd? nativeAd;
//
//   // Language Data (Copied exactly)
//   final List<Map<String, String>> topLanguages = [
//     {"name": "Arabic", "flag": "🇸🇦"},
//     {"name": "Bengali", "flag": "🇧🇩"},
//     {"name": "Dutch", "flag": "🇳🇱"},
//     {"name": "English", "flag": "🇺🇸"},
//     {"name": "French", "flag": "🇫🇷"},
//     {"name": "German", "flag": "🇩🇪"},
//     {"name": "Hindi", "flag": "🇮🇳"},
//     {"name": "Indonesian", "flag": "🇮🇩"},
//     {"name": "Italian", "flag": "🇮🇹"},
//     {"name": "Japanese", "flag": "🇯🇵"},
//     {"name": "Korean", "flag": "🇰🇷"},
//     {"name": "Malay", "flag": "🇲🇾"},
//     {"name": "Polish", "flag": "🇵🇱"},
//     {"name": "Portuguese", "flag": "🇵🇹"},
//     {"name": "Russian", "flag": "🇷🇺"},
//     {"name": "Spanish", "flag": "🇪🇸"},
//     {"name": "Tamil", "flag": "🇮🇳"},
//     {"name": "Thai", "flag": "🇹🇭"},
//     {"name": "Turkish", "flag": "🇹🇷"},
//   ];
//
//   // Ad Unit ID (Preserved)
//   static const String _nativeAdUnitId = 'ca-app-pub-8523132132584450/7378906532';
//
//   @override
//   void onInit() {
//     super.onInit();
//     _logAnalytics();
//     _loadSavedLanguage();
//     _checkInternetAndLoadAd();
//   }
//
//   void _logAnalytics() async {
//     try {
//       await FirebaseAnalytics.instance.logScreenView(screenName: 'InitialLanguageScreen');
//       debugPrint('InitialLanguageScreen: Analytics logged for screen view');
//     } catch (e) {
//       debugPrint('InitialLanguageScreen: Analytics error: $e');
//     }
//   }
//
//   Future<void> _checkInternetAndLoadAd() async {
//     final connectivityResult = await Connectivity().checkConnectivity();
//     bool hasInternet = connectivityResult != ConnectivityResult.none;
//     debugPrint('InitialLanguageScreen: Internet status: $hasInternet');
//     FirebaseAnalytics.instance.logEvent(
//       name: 'internet_status',
//       parameters: {'has_internet': hasInternet.toString()},
//     );
//
//     // Load native ad if internet is available and not web
//     if (hasInternet && !kIsWeb) {
//       _loadNativeAd();
//     }
//   }
//
//   void _loadNativeAd() {
//     nativeAd = NativeAd(
//       adUnitId: _nativeAdUnitId,
//       listener: NativeAdListener(
//         onAdLoaded: (ad) {
//           isNativeAdLoaded.value = true;
//           debugPrint('InitialLanguageScreen: Native Ad loaded successfully');
//         },
//         onAdFailedToLoad: (ad, error) {
//           debugPrint('InitialLanguageScreen: Native Ad failed to load: $error');
//           ad.dispose();
//           isNativeAdLoaded.value = false;
//         },
//       ),
//       request: const AdRequest(),
//       nativeTemplateStyle: NativeTemplateStyle(
//         templateType: TemplateType.medium,
//         mainBackgroundColor: Colors.white,
//         cornerRadius: 10.0,
//       ),
//     )..load();
//   }
//
//   Future<void> _loadSavedLanguage() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final savedLanguage = prefs.getString('selected_language');
//       if (savedLanguage != null) {
//         selectedLanguage.value = savedLanguage;
//         if (Get.context != null) {
//           await Get.context!.setLocale(LanguageUtils.getLocale(savedLanguage));
//         }
//       }
//     } catch (e) {
//       debugPrint('Error loading saved language: $e');
//     }
//   }
//
//   void updateSelectedLanguage(String? language) {
//     if (language != null) {
//       selectedLanguage.value = language;
//     }
//   }
//
//   Future<void> navigateToNext() async {
//     if (selectedLanguage.value.isEmpty) {
//       if (Get.context != null) {
//         ScaffoldMessenger.of(Get.context!).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Please select a language'.tr(),
//               style: const TextStyle(color: Colors.white),
//             ),
//             backgroundColor: const Color(0xFF0A6EFF),
//           ),
//         );
//       }
//       isLoading.value = false;
//       return;
//     }
//
//     isLoading.value = true;
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await Future.wait([
//         prefs.setString('selected_language', selectedLanguage.value),
//         prefs.setBool('hasCompletedSetup', true),
//         prefs.setBool('isFirstInstall', false),
//       ]);
//       debugPrint('InitialLanguageScreen: Saved selected_language: ${selectedLanguage.value}, hasCompletedSetup: true');
//
//       final locale = LanguageUtils.getLocale(selectedLanguage.value);
//       if (Get.context != null) {
//         await Get.context!.setLocale(locale);
//       }
//
//       isLoading.value = false;
//       // Navigate to Onboarding
//       Get.off(() => const OnboardingScreen());
//
//     } catch (e) {
//       debugPrint('Error saving preferences: $e');
//       isLoading.value = false;
//       if (Get.context != null) {
//         ScaffoldMessenger.of(Get.context!).showSnackBar(
//           SnackBar(
//             content: Text('Error saving language'.tr()),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
//
//   @override
//   void onClose() {
//     nativeAd?.dispose();
//     super.onClose();
//   }
// }