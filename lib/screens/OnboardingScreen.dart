import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import '../controllers/home_controller.dart';

import '../controllers/onboarding_controller.dart';
import '../widgets/NativeAdWidget.dart'; // Ensure this matches your file

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: controller.pageController,
                    onPageChanged: controller.onPageChanged,
                    itemCount: controller.onboardingImages.length,
                    itemBuilder: (context, index) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ShaderMask(
                              shaderCallback: (Rect bounds) {
                                return const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white,
                                    Colors.white,
                                    Colors.transparent
                                  ],
                                  stops: [0.0, 0.8, 1.0],
                                ).createShader(bounds);
                              },
                              blendMode: BlendMode.dstIn,
                              child: Image.asset(
                                controller.onboardingImages[index],
                                width: screenWidth,
                                height: screenHeight * 0.90,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Indicators
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    controller.onboardingImages.length,
                        (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: controller.currentPage.value == index ? 12 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: controller.currentPage.value == index
                            ? const Color(0xFF0A6EFF)
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                )),

                const SizedBox(height: 10),

                // Buttons
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: controller.skip,
                        child: Text(
                          'Skip'.tr(),
                          style: const TextStyle(
                            color: Color(0xFF0A6EFF),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: controller.next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A6EFF),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Obx(() => Text(
                          controller.currentPage.value == controller.onboardingImages.length - 1
                              ? 'Get Started'.tr()
                              : 'Next'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        )),
                      ),
                    ],
                  ),
                ),

                // Native Ad Area
                Obx(() {
                  // Logic: Show native ad only if NOT an interstitial page (even pages)
                  bool isInterstitialPage = controller.currentPage.value % 2 == 1;

                  if (!isInterstitialPage) {
                    return Column(
                      children: [
                        NativeAdWidget(adUnitId: OnboardingController.nativeAdUnitId),
                      ],
                    );
                  }
                  return const SizedBox(height: 60); // Keep spacing consistent? Or shrink
                }),

                const SizedBox(height: 50),
              ],
            ),
          ),

          // Swipe Hand Animation
          Obx(() {
            bool isInterstitialPage = controller.currentPage.value % 2 == 1;

            if (isInterstitialPage) {
              return Positioned(
                bottom: screenHeight * 0.05,
                left: 0,
                right: 0,
                child: Center(
                  child: AnimatedBuilder(
                    animation: controller.swipeAnimController,
                    builder: (context, child) {
                      final offsetX = math.sin(controller.swipeAnimController.value * 2 * math.pi) * 40;
                      final rotationAngle = math.sin(controller.swipeAnimController.value * 2 * math.pi) * (math.pi / 18);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.translate(
                            offset: Offset(offsetX, 0),
                            child: Transform.rotate(
                              angle: rotationAngle,
                              child: Transform.scale(
                                scale: controller.scaleAnimation.value,
                                child: const Icon(Icons.swipe, size: 60, color: Color(0xFF0A6EFF)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Swipe to continue'.tr(),
                            style: const TextStyle(
                              color: Color(0xFF0A6EFF),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}