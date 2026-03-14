import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';

import '../controllers/camera_ocr_controller.dart';
import '../widgets/CommonAppBar.dart';

class CameraOcrScreen extends StatelessWidget {
  final List<CameraDescription> cameras; // Kept for compatibility with your existing nav calls
  final XFile? initialImage;
  final String? initialSourceLanguage;
  final String? initialTargetLanguage;

  const CameraOcrScreen({
    super.key,
    required this.cameras,
    this.initialImage,
    this.initialSourceLanguage,
    this.initialTargetLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final CameraOcrController controller = Get.put(CameraOcrController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initialize(
        initialImage: initialImage,
        src: initialSourceLanguage,
        tgt: initialTargetLanguage,
      );
    });

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF1E90FF);
    final backgroundColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => CommonAppBar(
          sourceLanguage: controller.selectedSourceLanguage.value,
          targetLanguage: controller.selectedTargetLanguage.value,
          onSwapPressed: controller.swapLanguages,
          onSourceLanguageChanged: (val) {
            if (val != null) controller.updateSourceLanguage(val);
          },
          onTargetLanguageChanged: (val) {
            if (val != null) controller.updateTargetLanguage(val);
          },
        )),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Obx(() => ElevatedButton(
                onPressed: controller.isProcessing.value ? null : controller.scanImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: blueColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  elevation: 4,
                  shadowColor: const Color.fromRGBO(0, 0, 0, 0.3),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'NotoSansArabic',
                  ),
                ),
                child: Text('Scan Image'.tr()),
              )),
            ),
            const SizedBox(height: 24),

            // Image Preview
            Obx(() {
              if (controller.selectedImage.value != null) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color.fromRGBO(blueColor.red, blueColor.green, blueColor.blue, 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromRGBO(0, 0, 0, 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      controller.selectedImage.value!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            Text(
              'Extracted Text'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: 'NotoSansArabic',
              ),
            ),
            const SizedBox(height: 12),

            // Extracted Text
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                  border: Border.all(color: Color.fromRGBO(blueColor.red, blueColor.green, blueColor.blue, 0.2)),
                ),
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Obx(() => Text(
                    controller.extractedText.value.isEmpty
                        ? 'noTextExtracted'.tr()
                        : controller.extractedText.value,
                    style: TextStyle(
                      fontSize: 16,
                      color: controller.extractedText.value.contains('Error') || controller.extractedText.value.contains('No text detected')
                          ? Colors.red
                          : textColor,
                      height: 1.5,
                      fontFamily: 'NotoSansArabic',
                    ),
                  )),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Translation Header & Favorite
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => Text(
                  'Translated Text'.tr(namedArgs: {'language': controller.selectedTargetLanguage.value}),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    fontFamily: 'NotoSansArabic',
                  ),
                )),
                Obx(() => IconButton(
                  icon: Icon(
                    controller.isFavorite.value ? Icons.star : Icons.star_border,
                    color: controller.isFavorite.value ? Colors.yellow : textColor,
                  ),
                  onPressed: controller.translatedText.value.isNotEmpty ? controller.toggleFavorite : null,
                  tooltip: 'Favorite'.tr(),
                )),
              ],
            ),
            const SizedBox(height: 12),

            // Translated Text
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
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
                      color: controller.translatedText.value.contains('error') ? Colors.red : textColor,
                      height: 1.5,
                      fontFamily: 'NotoSansArabic',
                    ),
                  )),
                ),
              ),
            ),

            // Processing Indicator
            Obx(() {
              if (controller.isProcessing.value) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator(color: blueColor)),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }
}