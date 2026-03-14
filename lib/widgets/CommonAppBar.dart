import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans; // Import GetX
import '../screens/settings_drawer.dart';
import '../screens/language_selection_screen.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String sourceLanguage;
  final String? targetLanguage;
  final VoidCallback? onSwapPressed;
  final ValueChanged<String?>? onSourceLanguageChanged;
  final ValueChanged<String?>? onTargetLanguageChanged;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onFavoritePressed;

  const CommonAppBar({
    super.key,
    required this.sourceLanguage,
    this.targetLanguage,
    this.onSwapPressed,
    this.onSourceLanguageChanged,
    this.onTargetLanguageChanged,
    this.onSettingsPressed,
    this.onFavoritePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;
    final iconColor = theme.iconTheme.color ?? const Color(0xFF0A6EFF);
    final backgroundColor = isDarkTheme ? const Color(0xFF2E2E2E) : Colors.grey[200]!;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: Icon(Icons.settings, color: iconColor, size: 24),
        onPressed: onSettingsPressed ?? () {
          // Open Settings Drawer
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (BuildContext context) => const SettingsDrawer(),
          );
        },
        tooltip: 'Settings'.tr(),
      ),
      title: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 120),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Source Language Button
            Expanded(
              child: _buildLanguageButton(
                context,
                text: sourceLanguage,
                textColor: textColor,
                bgColor: backgroundColor,
                isSource: true,
                isSelectable: onSourceLanguageChanged != null,
              ),
            ),
            // Swap Button (only shown if targetLanguage and onSwapPressed are provided)
            if (targetLanguage != null && onSwapPressed != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onSwapPressed,
                child: Container(
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Icon(Icons.swap_horiz, color: iconColor, size: 16),
                ),
              ),
              const SizedBox(width: 4),
            ],
            // Target Language Button (only shown if targetLanguage is provided)
            if (targetLanguage != null)
              Expanded(
                child: _buildLanguageButton(
                  context,
                  text: targetLanguage!,
                  textColor: textColor,
                  bgColor: backgroundColor,
                  isSource: false,
                  isSelectable: onTargetLanguageChanged != null,
                ),
              ),
          ],
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(Icons.star_border, color: iconColor, size: 24),
          onPressed: onFavoritePressed ?? () {},
          tooltip: 'Favorites'.tr(),
        ),
      ],
      toolbarHeight: 56,
    );
  }

  Widget _buildLanguageButton(
      BuildContext context, {
        required String text,
        required Color textColor,
        required Color bgColor,
        required bool isSource,
        required bool isSelectable,
      }) {
    return GestureDetector(
      onTap: isSelectable
          ? () async {
        // Navigate to Language Selection using GetX
        // Note: The LanguageSelectionScreen we made earlier returns the result directly.
        final result = await Get.to(() => const LanguageSelectionScreen(type: 'translation'));

        if (result != null && result is String) {
          if (isSource) {
            onSourceLanguageChanged?.call(result);
          } else {
            onTargetLanguageChanged?.call(result);
          }
        }
      }
          : null,
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text.tr(), // Ensure translation is applied
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: 'NotoSans',
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}