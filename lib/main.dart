import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'controllers/theme_controller.dart';
import 'controllers/history_controller.dart';
import 'firebase_options.dart';
import 'screens/SplashScreen.dart';
import 'widgets/app_open_ad_widget.dart';
import 'utils/language_utils.dart';

// Cached SharedPreferences instance to avoid multiple getInstance() calls
late SharedPreferences _prefs;

Future<void> _initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase, EasyLocalization, and SharedPreferences in parallel
  final results = await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    EasyLocalization.ensureInitialized(),
    SharedPreferences.getInstance(),
  ]);
  
  // Cache the SharedPreferences instance
  _prefs = results[2] as SharedPreferences;

  // Initialize MobileAds in background (non-blocking) for faster startup
  if (!kIsWeb) {
    // Don't await - let it initialize in background
    MobileAds.instance.initialize().then((_) {
      debugPrint('Main: MobileAds initialized');
    });
  } else {
    debugPrint('Main: Skipping MobileAds initialization on web');
  }

  // Fire analytics events without awaiting (non-blocking)
  FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  FirebaseAnalytics.instance.logAppOpen();
}

Locale? _getSavedLocale() {
  final savedLanguage = _prefs.getString('selected_language');
  if (savedLanguage == null) return null;
  return LanguageUtils.getLocale(savedLanguage);
}

void main() async {

  await _initializeApp();

  // Initialize controllers early (they load data in background)
  Get.put(ThemeController());
  Get.put(HistoryController());

  // Load app open ad in background (non-blocking for faster startup)
  if (!kIsWeb) {
    AppOpenAdWidget.loadAndShowAppOpenAd().catchError((e) {
      debugPrint('Error showing App Open Ad: $e');
    });
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar'), Locale('bn'), Locale('de'), Locale('en'), Locale('es'),
        Locale('fr'), Locale('hi'), Locale('id'), Locale('it'), Locale('ja'),
        Locale('ko'), Locale('ms'), Locale('nl'), Locale('pl'), Locale('pt'),
        Locale('ru'), Locale('ta'), Locale('th'), Locale('tr'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: _getSavedLocale() ?? const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find();

    return Obx(() => GetMaterialApp(
      title: 'Hello Translates',
      debugShowCheckedModeBanner: false,
      themeMode: themeController.themeMode.value,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        iconTheme: const IconThemeData(color: Color(0xFF0A6EFF)),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
        iconTheme: const IconThemeData(color: Color(0xFF0A6EFF)),
      ),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: const SplashScreen(),
    ));
  }
}