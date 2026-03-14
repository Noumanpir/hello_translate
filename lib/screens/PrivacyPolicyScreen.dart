import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  Widget _buildSectionTitle(BuildContext context, String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildSubSectionTitle(BuildContext context, String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildBodyText(BuildContext context, String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          color: textColor,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, String text, Color textColor, {bool isSubItem = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubItem ? 24.0 : 16.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isSubItem ? '• ' : '• ',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: textColor,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                color: textColor,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16.0),
      child: Divider(height: 1, thickness: 1, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[700]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr('privacyPolicy') ?? 'Privacy Policy',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('PRIVACY POLICY') ?? 'Privacy Policy',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            _buildBodyText(context, 'Last updated: July 29, 2025', textColor),
            const SizedBox(height: 8),
            _buildBodyText(
              context,
              'Hello! Translate and Chat Voice ("we," "our," or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application, Hello! Translate and Chat Voice.',
              textColor,
            ),
            _buildBodyText(
              context,
              'By using the App, you agree to the collection and use of information in accordance with this policy.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '1. Information We Collect', textColor),
            _buildBodyText(
              context,
              'We may collect various types of information for different purposes to provide and improve our service to you.',
              textColor,
            ),
            _buildSubSectionTitle(context, '1.1 Information You Provide Directly:', textColor),
            _buildListItem(context, 'Translation Input: Text you enter for online translation.', textColor),
            _buildListItem(context, 'Image Input: Images captured via camera or selected from your gallery for OCR (Optical Character Recognition) and image translation.', textColor),
            _buildListItem(context, 'Voice Input: Audio data for voice-to-text translation (when "Chat Voice" feature is implemented).', textColor),
            _buildListItem(context, 'Language Preferences: Your chosen source and target languages for translation.', textColor),
            _buildSubSectionTitle(context, '1.2 Automatically Collected Information:', textColor),
            _buildListItem(context, 'Usage Data: Information on how you interact with the App, such as features used (e.g., text translation, OCR, offline translation, history, favorites), the frequency of use, and the duration of your sessions.', textColor),
            _buildListItem(context, 'Device Information: Details about your mobile device, including its model, operating system (e.g., Android version), unique device identifiers, and mobile network information.', textColor),
            _buildListItem(context, 'Location Information: While we do not actively track your precise location, some third-party services (like ad providers, if any are integrated) might collect general location data (e.g., country based on IP address) for analytical purposes.', textColor),
            _buildSubSectionTitle(context, '1.3 Permissions Required:', textColor),
            _buildListItem(context, 'Camera: To allow you to scan text from images and translate directly from your camera.', textColor),
            _buildListItem(context, 'Storage/Photos/Media: To allow you to select images from your gallery for translation.', textColor),
            _buildListItem(context, 'Microphone: For future voice translation and chat features.', textColor),
            _buildListItem(context, 'Internet Access: For online text translation, "More Apps" functionality, and possibly for analytics/ads.', textColor),
            _buildDivider(),
            _buildSectionTitle(context, '2. How We Use Your Information', textColor),
            _buildBodyText(
              context,
              'The information we collect is used for the following purposes:',
              textColor,
            ),
            _buildListItem(context, 'To Provide and Maintain Our Services:', textColor, isSubItem: true),
            _buildListItem(context, 'Performing online text translation and offline translation.', textColor, isSubItem: true),
            _buildListItem(context, 'Enabling OCR (Scan text from images, from camera) functionality.', textColor, isSubItem: true),
            _buildListItem(context, 'Facilitating voice conversation and voice-to-text translation (coming soon).', textColor, isSubItem: true),
            _buildListItem(context, 'Managing your translation history and favorites.', textColor, isSubItem: true),
            _buildListItem(context, 'To Improve and Personalize Your Experience:', textColor, isSubItem: true),
            _buildListItem(context, 'Understanding how users interact with the App to enhance its features and usability.', textColor, isSubItem: true),
            _buildListItem(context, 'Personalizing language settings and other preferences.', textColor, isSubItem: true),
            _buildListItem(context, 'For Analytics and Performance:', textColor, isSubItem: true),
            _buildListItem(context, 'Analyzing app usage patterns to identify trends and optimize performance.', textColor, isSubItem: true),
            _buildListItem(context, 'For Communication:', textColor, isSubItem: true),
            _buildListItem(context, 'Responding to your inquiries and support requests if you contact us.', textColor, isSubItem: true),
            _buildDivider(),
            _buildSectionTitle(context, '3. Sharing Your Information', textColor),
            _buildBodyText(
              context,
              'We value your privacy and are committed to keeping your data secure.',
              textColor,
            ),
            _buildListItem(context, 'We do not sell or rent your personal data to third parties.', textColor),
            _buildListItem(context, 'We may share non-personally identifiable aggregated usage data with third-party service providers (e.g., analytics services) to help us analyze how our App is used and improve it. This data cannot be used to identify you personally.', textColor),
            _buildListItem(context, 'We may disclose your information if required to do so by law or in response to valid requests by public authorities (e.g., a court or a government agency).', textColor),
            _buildDivider(),
            _buildSectionTitle(context, '4. Data Storage and Security', textColor),
            _buildListItem(context, 'Local Storage: Your translation history and favorite translations are primarily stored locally on your device using shared preferences for quick access and offline functionality. This data is not automatically uploaded to our servers.', textColor),
            _buildListItem(context, 'Online Translation Data: Text and image data sent for online translation are processed by third-party translation APIs. While these services typically process data ephemerally and do not store it for long, we recommend reviewing the privacy policies of any integrated translation service providers for their specific data handling practices.', textColor),
            _buildListItem(context, 'Security Measures: We implement industry-standard security measures to protect your information from unauthorized access, alteration, disclosure, or destruction. However, no method of transmission over the Internet or method of electronic storage is 100% secure.', textColor),
            _buildDivider(),
            _buildSectionTitle(context, '5. Your Choices and Rights', textColor),
            _buildListItem(context, 'Access and Control: You can manage and clear your translation history directly within the App\'s history screen.', textColor),
            _buildListItem(context, 'Device Permissions: You can enable or disable permissions like camera, storage, or microphone through your device settings at any time. Disabling certain permissions may limit the functionality of the App.', textColor),
            _buildDivider(),
            _buildSectionTitle(context, '6. Third-Party Links and Services', textColor),
            _buildBodyText(
              context,
              'Our App may contain links to other apps or services ("More Apps" and "Rate Us") that are not operated by us. If you click on a third-party link, you will be directed to that third party\'s site. We strongly advise you to review the Privacy Policy of every site you visit. We have no control over and assume no responsibility for the content, privacy policies, or practices of any third-party sites or services.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '7. Changes to This Privacy Policy', textColor),
            _buildBodyText(
              context,
              'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last updated" date at the top of this Privacy Policy. You are advised to review this Privacy Policy periodically for any changes. Changes to this Privacy Policy are effective when they are posted on this page.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '8. Contact Us', textColor),
            _buildBodyText(
              context,
              'If you have any questions or concerns about this Privacy Policy, please contact us:',
              textColor,
            ),
            _buildBodyText(context, 'By email:', textColor),
            _buildListItem(context, 'Dedicated Support: nsbsolutions2000@gmail.com', textColor, isSubItem: true),
            // _buildListItem(context, 'Gmail: sajjad.irshad.705@gmail.com', textColor, isSubItem: true),
            _buildBodyText(
              context,
              '*Note: Emails listed here are for informational purposes. You may need to manually copy and paste them into your email client.*',
              textColor,
            ),
            const SizedBox(height: 16),
            _buildBodyText(
              context,
              'We hope you enjoy using Hello! Translate and Chat Voice!',
              textColor,
            ),
          ],
        ),
      ),
    );
  }
}