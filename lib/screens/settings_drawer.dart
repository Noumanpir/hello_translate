import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../controllers/theme_controller.dart';
import '../utils/language_utils.dart';

// Screens
import 'rate-us-screen.dart';
import 'FAQScreen.dart';
import 'PrivacyPolicyScreen.dart';
import 'TermsOfUse.dart';
import 'language_selection_screen.dart';

class SettingsDrawer extends StatefulWidget {
  const SettingsDrawer({super.key});

  @override
  State<SettingsDrawer> createState() => _SettingsDrawerState();
}

class _SettingsDrawerState extends State<SettingsDrawer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  // Inject ThemeController
  final ThemeController _themeController = Get.find<ThemeController>();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.fastOutSlowIn,
    ));
    _controller.forward();
    FirebaseAnalytics.instance.logScreenView(screenName: 'SettingsDrawer');
  }

  void _showLanguageSelection(BuildContext context) async {
    // Use Get.to() for navigation
    final selectedLanguage = await Get.to(() => const LanguageSelectionScreen(type: 'ui'));

    if (selectedLanguage != null && selectedLanguage is String) {
      final localeCode = LanguageUtils.getTranslationCode(selectedLanguage);

      // Update EasyLocalization
      if (mounted) {
        await context.setLocale(Locale(localeCode));
        setState(() {}); // Rebuild to reflect language change immediately
      }

      FirebaseAnalytics.instance.logEvent(
        name: 'select_content',
        parameters: {'content_type': 'menu_item', 'item_id': 'language_options'},
      );
    }
  }

  void _shareApp() {
    Share.share(
      'Check out Hello! Translate and Chat Voice, the best app for text, image, and voice translation! Download it at: https://play.google.com/store/apps/details?id=com.hellotranslate.app',
      subject: 'Share Hello! Translate and Chat Voice',
    );
    FirebaseAnalytics.instance.logEvent(
      name: 'select_content',
      parameters: {'content_type': 'menu_item', 'item_id': 'share_app'},
    );
  }

  void _showComingSoonToast() {
    Fluttertoast.showToast(
      msg: 'Coming soon'.tr(),
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use Obx to listen to theme changes if needed,
    // though Theme.of(context) usually handles it if GetMaterialApp is set up correctly.
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[700]!;
    final secondaryTextColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[500]!;

    const upgradeGradient = LinearGradient(
      colors: [Color(0xFF6B4EFF), Color(0xFF7B4EFF)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );

    return SlideTransition(
      position: _offsetAnimation,
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * 0.05,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Hello! Translate'.tr(),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                              fontFamily: 'Inter',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: upgradeGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: constraints.maxWidth * 0.05,
                            vertical: 16,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Upgrade to PRO'.tr(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                        height: 1.2,
                                        fontFamily: 'Inter',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Unlock all premium features'.tr(),
                                      style: const TextStyle(
                                        color: Color(0xFFB0A9FF),
                                        fontSize: 14,
                                        height: 1.2,
                                        fontFamily: 'Inter',
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth * 0.3,
                                ),
                                child: ElevatedButton(
                                  onPressed: _showComingSoonToast,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF7B4EFF),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: constraints.maxWidth * 0.05,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                  child: Text(
                                    'Go'.tr(),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    _buildMenuItem(
                      icon: Icons.share,
                      label: 'Share App'.tr(),
                      onTap: _shareApp,
                      textColor: textColor,
                      iconColor: textColor,
                    ),
                    const SizedBox(height: 20),
                    _buildMenuItem(
                      icon: Icons.help_outline,
                      label: 'FAQ'.tr(),
                      onTap: () {
                        Get.to(() => const FAQScreen());
                        FirebaseAnalytics.instance.logEvent(
                          name: 'select_content',
                          parameters: {'content_type': 'menu_item', 'item_id': 'faq'},
                        );
                      },
                      textColor: textColor,
                      iconColor: textColor,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Settings'.tr(),
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Replaced Consumer with Obx for Theme
                    Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.brightness_6, color: textColor, size: 24),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  'Theme'.tr(),
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Inter',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DropdownButton<ThemeMode>(
                          value: _themeController.themeMode.value,
                          items: [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text(
                                'System'.tr(),
                                style: TextStyle(color: textColor),
                              ),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text(
                                'Light'.tr(),
                                style: TextStyle(color: textColor),
                              ),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text(
                                'Dark'.tr(),
                                style: TextStyle(color: textColor),
                              ),
                            ),
                          ],
                          onChanged: (ThemeMode? value) async {
                            if (value != null) {
                              await _themeController.setThemeMode(value);
                              Fluttertoast.showToast(
                                msg: '${'Theme changed to'.tr()} ${value.toString().split('.').last}',
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.black54,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                              FirebaseAnalytics.instance.logEvent(
                                name: 'select_content',
                                parameters: {
                                  'content_type': 'setting',
                                  'item_id': 'theme_mode',
                                  'value': value.toString().split('.').last,
                                },
                              );
                            }
                          },
                          underline: Container(),
                          icon: Icon(Icons.arrow_drop_down, color: textColor),
                        ),
                      ],
                    )),
                    const SizedBox(height: 24),
                    _buildMenuItem(
                      icon: Icons.language,
                      label: 'Language Options'.tr(),
                      onTap: () => _showLanguageSelection(context),
                      textColor: textColor,
                      iconColor: textColor,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'About App'.tr(),
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildMenuItem(
                      icon: Icons.feedback_outlined,
                      label: 'Feedback'.tr(),
                      onTap: () {
                        Get.to(() => const RateUsScreen());
                        FirebaseAnalytics.instance.logEvent(
                          name: 'select_content',
                          parameters: {'content_type': 'menu_item', 'item_id': 'feedback'},
                        );
                      },
                      textColor: textColor,
                      iconColor: textColor,
                    ),
                    const SizedBox(height: 20),
                    _buildMenuItem(
                      icon: Icons.shield_outlined,
                      label: 'Privacy Policy'.tr(),
                      onTap: () {
                        Get.to(() => const PrivacyPolicyScreen());
                        FirebaseAnalytics.instance.logEvent(
                          name: 'select_content',
                          parameters: {'content_type': 'menu_item', 'item_id': 'privacy_policy'},
                        );
                      },
                      textColor: textColor,
                      iconColor: textColor,
                    ),
                    const SizedBox(height: 20),
                    _buildMenuItem(
                      icon: Icons.description_outlined,
                      label: 'Terms of use'.tr(),
                      onTap: () {
                        Get.to(() => const TermsOfUseScreen());
                        FirebaseAnalytics.instance.logEvent(
                          name: 'select_content',
                          parameters: {'content_type': 'menu_item', 'item_id': 'terms_of_use'},
                        );
                      },
                      textColor: textColor,
                      iconColor: textColor,
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: Text(
                        'Version: 1.1.7'.tr(),
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color textColor,
    required Color iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Inter',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}