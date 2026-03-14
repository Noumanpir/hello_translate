// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_analytics/firebase_analytics.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'InitialLanguageScreen.dart';
// import 'app_open_ad_manager.dart';
// import 'SimplifiedHomeScreen.dart';
//
// class LoadingScreen extends StatefulWidget {
//   const LoadingScreen({super.key});
//
//   @override
//   _LoadingScreenState createState() => _LoadingScreenState();
// }
//
// class _LoadingScreenState extends State<LoadingScreen> with SingleTickerProviderStateMixin {
//   final AppOpenAdManager _adManager = AppOpenAdManager();
//   double _progress = 0.0;
//   late AnimationController _controller;
//   late Animation<double> _animation;
//   bool _isAdLoaded = false;
//   bool _hasNavigated = false;
//
//   @override
//   void initState() {
//     super.initState();
//     FirebaseAnalytics.instance.logScreenView(screenName: 'LoadingScreen');
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 5),
//     );
//
//     _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller)
//       ..addListener(() {
//         if (mounted) {
//           setState(() {
//             _progress = _animation.value;
//           });
//         }
//       });
//
//     // Start animation and set a fallback timer for navigation
//     _controller.forward().then((_) {
//       if (!_hasNavigated) {
//         _showAdAndNavigate();
//       }
//     });
//
//     // Fallback timer to ensure navigation even if ad or animation fails
//     Future.delayed(const Duration(seconds: 6), () {
//       if (!_hasNavigated && mounted) {
//         debugPrint('LoadingScreen: Fallback navigation triggered');
//         _navigateToNextScreen();
//       }
//     });
//
//     if (!kIsWeb) {
//       _adManager.loadAd(
//         onAdLoaded: () {
//           debugPrint('LoadingScreen: Ad loaded');
//           if (mounted) {
//             setState(() {
//               _isAdLoaded = true;
//             });
//             if (!_hasNavigated) {
//               _showAdAndNavigate();
//             }
//           }
//         },
//         onAdFailed: () {
//           debugPrint('LoadingScreen: Ad failed to load');
//           if (!_hasNavigated && mounted) {
//             _navigateToNextScreen();
//           }
//         },
//       );
//     }
//   }
//
//   Future<void> _showAdAndNavigate() async {
//     if (_hasNavigated) return;
//     _hasNavigated = true;
//
//     if (_isAdLoaded && !kIsWeb) {
//       _adManager.showAdIfAvailable(context, () {
//         if (mounted) {
//           _navigateToNextScreen();
//         }
//       });
//     } else {
//       _navigateToNextScreen();
//     }
//   }
//
//   Future<void> _navigateToNextScreen() async {
//     if (_hasNavigated) return;
//     _hasNavigated = true;
//
//     if (mounted) {
//       debugPrint('LoadingScreen: Navigating to InitialLanguageScreen');
//       Navigator.popAndPushNamed(context, '/initial-language');
//     } else {
//       debugPrint('LoadingScreen: Widget not mounted, navigation skipped');
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _adManager.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Stack(
//           children: [
//             Center(
//               child: Image.asset(
//                 'assets/images/loading_image.png',
//                 width: screenWidth * 0.5,
//                 height: screenWidth * 0.5,
//                 fit: BoxFit.contain,
//               ),
//             ),
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Loading',
//                           style: TextStyle(
//                             fontSize: screenWidth * 0.045,
//                             fontWeight: FontWeight.w500,
//                             fontFamily: 'NotoSans',
//                             color: Colors.black,
//                           ),
//                         ),
//                         Text(
//                           '${(_progress * 100).toInt()}%',
//                           style: TextStyle(
//                             fontSize: screenWidth * 0.045,
//                             fontWeight: FontWeight.w500,
//                             fontFamily: 'NotoSans',
//                             color: Colors.black,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                     child: LinearProgressIndicator(
//                       value: _progress,
//                       backgroundColor: Colors.grey[300],
//                       valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0A6EFF)),
//                       minHeight: 12,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                   ),
//                   SizedBox(height: screenHeight * 0.02),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }