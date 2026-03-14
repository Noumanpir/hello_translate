import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../screens/SimplifiedHomeScreen.dart';



class OnboardingScreen extends StatelessWidget {
  final OnboardingController controller = Get.put(OnboardingController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => WillPopScope(
      onWillPop: () async {
        // Prevent back if rewarded ad is visible
        if (controller.isRewardedAdVisible.value) {
          return false;
        }
        return true; // Otherwise allow back
      },
      child: Scaffold(
        body: PageView(
          controller: controller.pageController,
          onPageChanged: controller.onPageChanged,
          children: controller.onboardingImages.map((image) {
            return Image.asset(image, fit: BoxFit.cover);
          }).toList(),
        ),
      ),
    ));
  }
}

class OnboardingController extends GetxController with GetSingleTickerProviderStateMixin {
  // Page Control
  var currentPage = 0.obs;
  final PageController pageController = PageController();
  var isRewardedAdVisible = false.obs; // NEW

  // Animation Control
  late AnimationController swipeAnimController;
  late Animation<double> scaleAnimation;

  // Ad Control
  InterstitialAd? _interstitialAd;
  var isInterstitialAdLoaded = false.obs;
  var isNativeAdLoaded = false.obs;
  Key nativeAdKey = UniqueKey();

  static const String nativeAdUnitId = 'ca-app-pub-8523132132584450/4686559588';
  static const String _interstitialAdUnitId = 'ca-app-pub-8523132132584450/7644880596';


  final List<String> onboardingImages = [
    'assets/images/translate_text.jpeg',
    'assets/images/voice_translation.jpeg',
    'assets/images/camera_translation.jpeg',
    'assets/images/image_translation.jpeg',
    'assets/images/pdf_translation.jpeg',
    'assets/images/face_to_face.jpeg',
  ];

  @override
  void onInit() {
    super.onInit();
    FirebaseAnalytics.instance.logScreenView(screenName: 'OnboardingScreen');

    // Ads Init
    if (!kIsWeb) {
      MobileAds.instance.initialize().then((_) {
        debugPrint('MobileAds initialized successfully');
        _loadInterstitialAd(1);
      });
    }


    // Animation Init
    swipeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )
      ..repeat(reverse: true);

    scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: swipeAnimController, curve: Curves.easeInOut),
    );

    _checkOnboardingStatus();
  }

  void onPageChanged(int index) {
    currentPage.value = index;

    // Logic: Refresh Native Ad on non-interstitial (even) pages
    if (!_isInterstitialPage(index)) {
      nativeAdKey = UniqueKey();
      isNativeAdLoaded.value = false;
    }

    // Preload Logic based on page
    if (_isInterstitialPage(index)) {
      _showInterstitialAd(() {
        _loadInterstitialAd(index + 2);
      });
    } else {
      final nextIndex = index + 1;
      if (_isInterstitialPage(nextIndex)) {
        _loadInterstitialAd(nextIndex);
      }
    }
  }

  bool _isInterstitialPage(int index) {
    return index % 2 == 1 && index >= 0;
  }

  // ---------------------------------------------------------------------------
  // 📢 AD LOGIC
  // ---------------------------------------------------------------------------

  void _loadInterstitialAd(int pageIndex) {
    if (!_isInterstitialPage(pageIndex) || kIsWeb) return;

    _disposeInterstitialAd();

    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          isInterstitialAdLoaded.value = true;
          debugPrint('Interstitial loaded for page: $pageIndex');
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitialAd = null;
          isInterstitialAdLoaded.value = false;
        },
      ),
    );
  }

  void _showInterstitialAd(VoidCallback onAdDismissed) {
    if (isInterstitialAdLoaded.value && _interstitialAd != null && !kIsWeb) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (InterstitialAd ad) {
          ad.dispose();
          _interstitialAd = null;
          isInterstitialAdLoaded.value = false;
          onAdDismissed();
        },
        onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
          debugPrint('Interstitial failed to show: $error');
          ad.dispose();
          _interstitialAd = null;
          isInterstitialAdLoaded.value = false;
          onAdDismissed();
        },
      );
      _interstitialAd!.show();
    } else {
      debugPrint('Interstitial not ready, proceeding without it.');
      onAdDismissed();
    }
  }

  void _disposeInterstitialAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    isInterstitialAdLoaded.value = false;
  }

  void onNativeAdLoaded(bool isLoaded) {
    isNativeAdLoaded.value = isLoaded;
  }

  // ---------------------------------------------------------------------------
  // 🧭 NAVIGATION LOGIC
  // ---------------------------------------------------------------------------

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    if (hasSeenOnboarding) {
      Get.offAll(() => const TranslateHomePage());
    }
  }

  Future<void> _markOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
  }

  void next() async {
    await _markOnboardingCompleted();

    if (currentPage.value < onboardingImages.length - 1) {
      final targetPage = currentPage.value + 1;

      if (_isInterstitialPage(targetPage)) {
        _showInterstitialAd(() {
          pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut
          );
        });
      } else {
        pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut
        );

        final nextIndex = targetPage + 1;
        if (_isInterstitialPage(nextIndex)) {
          _loadInterstitialAd(nextIndex);
        }
      }
    } else {
      _showInterstitialAd(() {
        Get.offAll(() => const TranslateHomePage());
      });
    }
  }

  void skip() async {
    await _markOnboardingCompleted();
    _showInterstitialAd(() {
      Get.offAll(() => const TranslateHomePage());
    });
  }


    @override
    void onClose() {
      swipeAnimController.dispose();
      pageController.dispose();
      _disposeInterstitialAd();
      super.onClose();
    }
  }
