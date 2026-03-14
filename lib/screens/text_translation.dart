import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import '../controllers/text_translation_controller.dart';
import '../widgets/NativeAdWidget.dart';
import '../widgets/CommonAppBar.dart';

class TextTranslationScreen extends StatelessWidget {
  final String initialSourceLanguage;
  final String initialTargetLanguage;
  final bool offlineMode;

  const TextTranslationScreen({
    super.key,
    required this.initialSourceLanguage,
    required this.initialTargetLanguage,
    required this.offlineMode,
  });

  @override
  Widget build(BuildContext context) {
    final TextTranslationController controller = Get.put(TextTranslationController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initialize(initialSourceLanguage, initialTargetLanguage, offlineMode);
    });

    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final blueColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final backgroundColor = isDarkTheme ? const Color(0xFF1F1F1F) : Colors.grey[200]!;

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) return;
        controller.clearText();
        // The pop is prevented, so we can safely call the pop again.
        // to allow the user to navigate back.
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Obx(() => CommonAppBar(
            sourceLanguage: controller.sourceLanguage.value,
            targetLanguage: controller.targetLanguage.value,
            onSwapPressed: controller.swapLanguages,
            onSourceLanguageChanged: (newLang) {
              if (newLang != null) controller.updateSourceLanguage(newLang);
            },
            onTargetLanguageChanged: (newLang) {
              if (newLang != null) controller.updateTargetLanguage(newLang);
            },
            onSettingsPressed: controller.clearText,
          )),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = constraints.maxHeight - MediaQuery.of(context).viewInsets.bottom;
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            FocusScope.of(context).requestFocus(controller.focusNode);
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: double.infinity,
                              height: (availableHeight * 0.4).clamp(200.0, 300.0),
                              decoration: BoxDecoration(
                                color: backgroundColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.all(16),
                              child: Stack(
                                children: [
                                  TextField(
                                    controller: controller.textController,
                                    focusNode: controller.focusNode,
                                    maxLines: null,
                                    expands: false,
                                    style: TextStyle(
                                      color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                                      fontWeight: FontWeight.w600,
                                      fontSize: 20,
                                      fontFamily: 'NotoSans',
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Start typing...'.tr(),
                                      hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 20,
                                        fontFamily: 'NotoSans',
                                      ),
                                      border: InputBorder.none,
                                      isCollapsed: true,
                                      contentPadding: const EdgeInsets.only(bottom: 60),
                                    ),
                                    cursorColor: blueColor,
                                    textAlignVertical: TextAlignVertical.top,
                                  ),

                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: Obx(() {
                                      if (!controller.isTyping.value) return const SizedBox.shrink();

                                      return ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context).size.width - 48,
                                        ),
                                        child: Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          alignment: WrapAlignment.end,
                                          children: [
                                            _circleIconButton(
                                              icon: Icons.translate,
                                              backgroundColor: blueColor,
                                              onPressed: controller.translateText,
                                              tooltip: 'Translate'.tr(),
                                            ),
                                            _circleIconButton(
                                              icon: Icons.clear,
                                              backgroundColor: blueColor,
                                              onPressed: controller.clearText,
                                              tooltip: 'Clear'.tr(),
                                            ),
                                            _circleIconButton(
                                              icon: Icons.volume_up,
                                              backgroundColor: blueColor,
                                              onPressed: controller.speakText,
                                              tooltip: 'Speak'.tr(),
                                            ),
                                            _circleIconButton(
                                              icon: Icons.copy,
                                              backgroundColor: blueColor,
                                              onPressed: controller.copyText,
                                              tooltip: 'Copy'.tr(),
                                            ),
                                            _circleIconButton(
                                              icon: Icons.share,
                                              backgroundColor: blueColor,
                                              onPressed: controller.shareText,
                                              tooltip: 'Share'.tr(),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Obx(() {
                          if (controller.isTranslating.value) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: LinearProgressIndicator(),
                            );
                          }
                          return const SizedBox.shrink();
                        }),

                        const SizedBox(height: 16),

                        if (!kIsWeb && !offlineMode)
                          NativeAdWidget(
                            adUnitId: kDebugMode
                                ? 'ca-app-pub-8523132132584450/7644880596'
                                : 'ca-app-pub-8523132132584450/7644880596',
                          ),


                        SizedBox(
                          height: MediaQuery.of(context).viewInsets.bottom > 0
                              ? MediaQuery.of(context).viewInsets.bottom + 20
                              : 20,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required Color backgroundColor,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}