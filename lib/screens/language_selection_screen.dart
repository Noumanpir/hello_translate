import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';

import '../controllers/language_selection_controller.dart';

class LanguageSelectionScreen extends StatelessWidget {
  final String type; // Kept for compatibility with SettingsDrawer

  const LanguageSelectionScreen({
    super.key,
    this.type = 'normal',
  });

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final LanguageSelectionController controller = Get.put(LanguageSelectionController());

    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = isDarkTheme ? Colors.white : Colors.black;
    final blueColor = Theme.of(context).iconTheme.color ?? const Color(0xFF0A6EFF);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: blueColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller.searchController,
            decoration: InputDecoration(
              hintText: 'Search language...'.tr(),
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ),
      ),
      body: Obx(() => ListView.builder(
        itemCount: controller.filteredLanguages.length,
        itemBuilder: (context, index) {
          final language = controller.filteredLanguages[index];
          return ListTile(
            title: Text(
              language,
              style: TextStyle(
                color: textColor,
                fontFamily: 'NotoSansArabic',
                fontSize: 16,
              ),
            ),
            onTap: () => controller.selectLanguage(language),
          );
        },
      )),
    );
  }
}