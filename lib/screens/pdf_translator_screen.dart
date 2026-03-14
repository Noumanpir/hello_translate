import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';

import '../controllers/pdf_controller.dart';
import '../widgets/CommonAppBar.dart';
import '../widgets/NativeAdWidget.dart';
import 'favorite_screen.dart';
import 'settings_drawer.dart';

class PdfTranslatorScreen extends StatelessWidget {
  const PdfTranslatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final PdfController controller = Get.put(PdfController());

    final theme = Theme.of(context);
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final backgroundColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;
    final secondaryBackgroundColor = isDarkTheme ? const Color(0xFF2E2E2E) : Colors.grey[300]!;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => CommonAppBar(
          sourceLanguage: controller.sourceLanguage.value,
          targetLanguage: controller.targetLanguage.value,
          onSwapPressed: controller.swapLanguages,
          onSourceLanguageChanged: (val) {
            if (val != null) controller.updateSourceLanguage(val);
          },
          onTargetLanguageChanged: (val) {
            if (val != null) controller.updateTargetLanguage(val);
          },
          onSettingsPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              enableDrag: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const SettingsDrawer(),
            );
          },
          onFavoritePressed: () {
            Get.to(() => const FavoritesScreen());
          },
        )),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upload Button
            Center(
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(blueColor.red, blueColor.green, blueColor.blue, 0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: controller.pickAndExtractPdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blueColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'NotoSans'),
                  ),
                  child: Text('Upload Pdf'.tr()),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Extracted Text Header
            Text(
              'Extracted Text'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: 'NotoSans',
              ),
            ),
            const SizedBox(height: 12),

            // Extracted Text Box
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: secondaryBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.2), blurRadius: 8, offset: Offset(0, 2)),
                  ],
                  border: Border.all(color: Color.fromRGBO(blueColor.red, blueColor.green, blueColor.blue, 0.2)),
                ),
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Obx(() => Text(
                    controller.extractedText.value.isEmpty
                        ? 'noTextDetected'.tr()
                        : controller.extractedText.value,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color.fromRGBO(textColor.red, textColor.green, textColor.blue, 0.9),
                      height: 1.5,
                      fontFamily: 'NotoSans',
                    ),
                  )),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Native Ad (UI Preserved)
            const NativeAdWidget(
              adUnitId: 'ca-app-pub-8523132132584450/4686559588',
            ),

            const SizedBox(height: 24),

            // Translated Text Header
            Obx(() => Text(
              '${'Translated Text'.tr()} (${controller.targetLanguage.value})',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: 'NotoSans',
              ),
            )),
            const SizedBox(height: 12),

            // Translated Text Box
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: secondaryBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.2), blurRadius: 8, offset: Offset(0, 2)),
                  ],
                  border: Border.all(color: Color.fromRGBO(blueColor.red, blueColor.green, blueColor.blue, 0.2)),
                ),
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Obx(() => Text(
                    controller.translatedText.value.isEmpty
                        ? 'noTranslationYet'.tr()
                        : controller.translatedText.value,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color.fromRGBO(textColor.red, textColor.green, textColor.blue, 0.9),
                      height: 1.5,
                      fontFamily: 'NotoSans',
                    ),
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}