import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// 🔴 FIX: Import GetX and hide 'Trans' to avoid conflict with EasyLocalization
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../utils/language_utils.dart';
import 'OnboardingScreen.dart'; // Required for direct navigation

class InitialLanguageScreen extends StatefulWidget {
  const InitialLanguageScreen({super.key});

  @override
  _InitialLanguageScreenState createState() => _InitialLanguageScreenState();
}

class _InitialLanguageScreenState extends State<InitialLanguageScreen> {
  String? _selectedLanguage = 'English';
  bool _isLoading = false;
  bool _hasInternet = false;
  NativeAd? _nativeAd;
  bool _isNativeAdLoaded = false;

  // Language list sorted alphabetically A-Z (Preserved)
  final List<Map<String, String>> _topLanguages = [
    {"name": "Arabic", "flag": "🇸🇦"},
    {"name": "Bengali", "flag": "🇧🇩"},
    {"name": "Dutch", "flag": "🇳🇱"},
    {"name": "English", "flag": "🇺🇸"},
    {"name": "French", "flag": "🇫🇷"},
    {"name": "German", "flag": "🇩🇪"},
    {"name": "Hindi", "flag": "🇮🇳"},
    {"name": "Indonesian", "flag": "🇮🇩"},
    {"name": "Italian", "flag": "🇮🇹"},
    {"name": "Japanese", "flag": "🇯🇵"},
    {"name": "Korean", "flag": "🇰🇷"},
    {"name": "Malay", "flag": "🇲🇾"},
    {"name": "Polish", "flag": "🇵🇱"},
    {"name": "Portuguese", "flag": "🇵🇹"},
    {"name": "Russian", "flag": "🇷🇺"},
    {"name": "Spanish", "flag": "🇪🇸"},
    {"name": "Tamil", "flag": "🇮🇳"},
    {"name": "Thai", "flag": "🇹🇭"},
    {"name": "Turkish", "flag": "🇹🇷"},
  ];

  // Native ad unit ID for sticky bottom ad (Preserved)
  static const String _nativeAdUnitId = 'ca-app-pub-8523132132584450/7378906532';

  @override
  void initState() {
    super.initState();
    _logAnalytics();
    _loadSavedLanguage();
    _checkInternetAndLoadAd();
  }

  void _logAnalytics() async {
    try {
      await FirebaseAnalytics.instance.logScreenView(screenName: 'InitialLanguageScreen');
      debugPrint('InitialLanguageScreen: Analytics logged for screen view');
    } catch (e) {
      debugPrint('InitialLanguageScreen: Analytics error: $e');
    }
  }

  Future<void> _checkInternetAndLoadAd() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    _hasInternet = connectivityResult != ConnectivityResult.none;
    debugPrint('InitialLanguageScreen: Internet status: $_hasInternet');
    FirebaseAnalytics.instance.logEvent(
      name: 'internet_status',
      parameters: {'has_internet': _hasInternet.toString()},
    );

    // Load native ad if internet is available
    if (_hasInternet && !kIsWeb) {
      _loadNativeAd();
    }
  }

  void _loadNativeAd() {
    _nativeAd = NativeAd(
      adUnitId: _nativeAdUnitId,
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isNativeAdLoaded = true;
          });
          debugPrint('InitialLanguageScreen: Native Ad loaded successfully');
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('InitialLanguageScreen: Native Ad failed to load: $error');
          ad.dispose();
          setState(() {
            _isNativeAdLoaded = false;
          });
        },
      ),
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: Colors.white,
        cornerRadius: 10.0,
      ),
    )..load();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString('selected_language');
      if (savedLanguage != null && mounted) {
        setState(() {
          _selectedLanguage = savedLanguage;
        });
        await context.setLocale(LanguageUtils.getLocale(savedLanguage));
      }
    } catch (e) {
      debugPrint('Error loading saved language: $e');
    }
  }

  Future<void> _navigateToNext() async {
    if (_selectedLanguage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a language'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF0A6EFF),
        ),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setString('selected_language', _selectedLanguage!),
        prefs.setBool('hasCompletedSetup', true),
        prefs.setBool('isFirstInstall', false),
      ]);
      debugPrint('InitialLanguageScreen: Saved selected_language: $_selectedLanguage, hasCompletedSetup: true');

      final locale = LanguageUtils.getLocale(_selectedLanguage!);
      await context.setLocale(locale);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // 🟡 UPDATE: Replaced Navigator with Get.off
        Get.off(() => const OnboardingScreen());
      }
    } catch (e) {
      debugPrint('Error saving preferences: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving language'.tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A6EFF),
        elevation: 0.5,
        leadingWidth: screenWidth * 0.6,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select Language'.tr(),
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.055,
                fontWeight: FontWeight.bold,
                overflow: TextOverflow.ellipsis,
              ),
              maxLines: 1,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              onPressed: _isLoading
                  ? null
                  : () {
                setState(() {
                  _isLoading = true;
                });
                _navigateToNext();
              },
              icon: _isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Icon(
                Icons.check,
                size: 28,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Main scrollable language list
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: _isNativeAdLoaded ? 370 : 0, // Reserve space for ad
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: _topLanguages.length,
                itemBuilder: (context, index) {
                  final lang = _topLanguages[index];
                  final isSelected = lang["name"] == _selectedLanguage;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Card(
                      elevation: 2,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF0A6EFF) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: RadioListTile<String>(
                        value: lang["name"]!,
                        groupValue: _selectedLanguage,
                        onChanged: (String? value) {
                          setState(() {
                            _selectedLanguage = value;
                          });
                        },
                        title: Row(
                          children: [
                            Text(
                              lang["flag"]!,
                              style: TextStyle(
                                fontSize: screenWidth * 0.07,
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.04),
                            Expanded(
                              child: Text(
                                lang["name"]!,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.045,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected ? const Color(0xFF0A6EFF) : Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        activeColor: const Color(0xFF0A6EFF),
                        controlAffinity: ListTileControlAffinity.trailing,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Sticky native ad at bottom
            if (_isNativeAdLoaded && _nativeAd != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 370,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.1),
                        blurRadius: 8,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: AdWidget(ad: _nativeAd!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}