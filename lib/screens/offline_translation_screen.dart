import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';

import '../controllers/offline_translation_controller.dart';

class OfflineTranslationScreen extends StatelessWidget {
  const OfflineTranslationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OfflineTranslationController());
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final containerColor = isDark ? const Color(0xFF2E2E2E) : Colors.white;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Offline Translation'.tr(), style: TextStyle(color: textColor, fontFamily: 'NotoSansArabic')),
        backgroundColor: theme.scaffoldBackgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: blueColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [

            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('From'.tr(), style: TextStyle(color: Colors.blue, fontSize: 14)),
                        _buildLanguageDropdown(
                            context,
                            controller: controller,
                            isSource: true,
                            textColor: blueColor
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: TextField(
                        controller: controller.textController,
                        onChanged: controller.onTextChanged,
                        style: TextStyle(fontSize: 22, color: textColor, fontWeight: FontWeight.w500),
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: 'Enter text...'.tr(),
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 🔄 Swap & Translate Button (Center)
            SizedBox(
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color.fromRGBO(158, 158, 158, 0.2)),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.swap_horiz, color: blueColor, size: 28),
                          onPressed: controller.swapLanguages,
                          tooltip: 'Swap Languages'.tr(),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    child: FloatingActionButton.small(
                      onPressed: controller.translate,
                      backgroundColor: blueColor,
                      elevation: 2,
                      child: const Icon(Icons.translate, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            // ----------------------------------------------------
            // 2. Lower Box (Output)
            // ----------------------------------------------------
            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Obx(() {
                        if (controller.isTranslating.value) {
                          return Center(child: CircularProgressIndicator(color: blueColor));
                        }
                        if (controller.translatedText.value.isEmpty) {
                          return Text(
                            'Translation'.tr(),
                            style: TextStyle(color: Colors.grey[400], fontSize: 22),
                          );
                        }
                        return SingleChildScrollView(
                          child: Text(
                            controller.translatedText.value,
                            style: TextStyle(fontSize: 22, color: textColor, fontWeight: FontWeight.w500),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildLanguageDropdown(
                            context,
                            controller: controller,
                            isSource: false,
                            textColor: blueColor
                        ),
                        IconButton(
                          icon: Icon(Icons.copy, color: Colors.grey[400], size: 20),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------
  // Custom Dropdown Builder with Download Progress Logic
  // --------------------------------------------------------
  Widget _buildLanguageDropdown(
      BuildContext context, {
        required OfflineTranslationController controller,
        required bool isSource,
        required Color textColor,
      }) {
    return GestureDetector(
      onTap: () {
        Get.bottomSheet(
          Container(
            height: Get.height * 0.7,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Select Language'.tr(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: controller.supportedLanguages.length,
                    itemBuilder: (context, index) {
                      String lang = controller.supportedLanguages[index];

                      return Obx(() {
                        // Check states
                        bool isDownloading = controller.downloadingModels.contains(lang);
                        bool isDownloaded = controller.downloadedModels.contains(lang);

                        return ListTile(
                          title: Text(lang, style: TextStyle(color: textColor)),
                          trailing: SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: isDownloading
                              // 1. Downloading -> Show Spinner
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                                  : isDownloaded
                              // 2. Downloaded -> Show Delete/Check Icon (NO Download Icon)
                                  ? IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                tooltip: 'Delete Model',
                                onPressed: () => controller.deleteLanguage(lang),
                              )
                              // 3. Not Downloaded -> Show Download Icon
                                  : IconButton(
                                icon: const Icon(Icons.download_rounded, color: Colors.blue),
                                onPressed: () => controller.downloadLanguage(lang),
                              ),
                            ),
                          ),
                          onTap: () {
                            // Selection Logic
                            if (isSource) {
                              controller.updateSourceLanguage(lang);
                            } else {
                              controller.updateTargetLanguage(lang);
                            }
                            Get.back(); // Close sheet

                            // Prompt if selected language is not downloaded
                            if (!isDownloaded && !isDownloading) {
                              Get.snackbar(
                                'Download Required'.tr(),
                                'Please download $lang to use it offline.'.tr(),
                                backgroundColor: Colors.black87,
                                colorText: Colors.white,
                                duration: const Duration(seconds: 4),
                                mainButton: TextButton(
                                  onPressed: () => controller.downloadLanguage(lang),
                                  child: Text('Download'.tr(), style: const TextStyle(color: Colors.amber)),
                                ),
                              );
                            }
                          },
                        );
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          isScrollControlled: true,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 4)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => Text(
              isSource ? controller.sourceLanguage.value : controller.targetLanguage.value,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            )),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, size: 18, color: textColor),
          ],
        ),
      ),
    );
  }
}