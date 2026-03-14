import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

// Mock OfflineTranslator class (replace with actual implementation)
class OfflineTranslator {
  Future<String> translate(String text, String sourceLang, String targetLang, BuildContext? context) async {
    return 'Offline: $text';
  }

  Future<String> downloadModel(String sourceLang, String targetLang, BuildContext? context) async {
    return 'Successfully downloaded model';
  }

  void dispose() {}
}

Widget buildOfflineModeWidget({
  required bool offlineMode,
  required Color textColor,
  required Color blueColor,
  required Color backgroundColor,
  required Color secondaryBackgroundColor,
  required VoidCallback onChanged, // Navigates to the new screen
  required BuildContext context,
  required Function(VoidCallback) showAds,
}) {
  return InkWell(
    onTap: onChanged, // Tap action handled by controller (Navigate to screen)
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 60,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.airplanemode_active,color: textColor), // Use consistent icon
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Offline Translation'.tr(), // Key: Offline Translation
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w400,
                fontFamily: 'NotoSansArabic',
              ),
            ),
          ),
          // Arrow icon indicates navigation
          Icon(
              Icons.arrow_forward_ios,
              color: Color.fromRGBO(textColor.red, textColor.green, textColor.blue, 0.5),
              size: 16
          ),
        ],
      ),
    ),
  );
}