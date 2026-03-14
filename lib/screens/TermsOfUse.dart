import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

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
          context.tr('Terms of Use') ?? 'Terms of Use',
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
              context.tr('TERMS OF USE') ?? 'Terms of Use',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            _buildBodyText(context, 'Last updated: August 3, 2025', textColor),
            const SizedBox(height: 8),
            _buildBodyText(
              context,
              'Welcome to Hello! Translate and Chat Voice ("App"). These Terms of Use ("Terms") govern your use of the App. By accessing or using the App, you agree to be bound by these Terms. If you do not agree, please do not use the App.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '1. Acceptance of Terms', textColor),
            _buildBodyText(
              context,
              'By using the App, you confirm that you are at least 13 years old and agree to comply with these Terms. We may update these Terms from time to time, and continued use of the App constitutes acceptance of the updated Terms.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '2. Use of the App', textColor),
            _buildBodyText(
              context,
              'The App provides translation services for text, images, and (in future updates) voice inputs. You agree to use the App only for lawful purposes and in accordance with these Terms.',
              textColor,
            ),
            _buildListItem(context, 'Permitted Uses:', textColor, isSubItem: true),
            _buildListItem(context, 'Translating text, images, or voice inputs for personal or professional use.', textColor, isSubItem: true),
            _buildListItem(context, 'Saving translation history and favorites for personal reference.', textColor, isSubItem: true),
            _buildListItem(context, 'Using offline mode for translations when internet access is unavailable.', textColor, isSubItem: true),
            _buildListItem(context, 'Prohibited Uses:', textColor, isSubItem: true),
            _buildListItem(context, 'Using the App to translate or distribute illegal, harmful, or offensive content.', textColor, isSubItem: true),
            _buildListItem(context, 'Attempting to reverse-engineer, hack, or interfere with the App’s functionality.', textColor, isSubItem: true),
            _buildListItem(context, 'Using the App in a way that violates any applicable laws or regulations.', textColor, isSubItem: true),
            _buildDivider(),
            _buildSectionTitle(context, '3. Intellectual Property', textColor),
            _buildBodyText(
              context,
              'The App and its content, including but not limited to text, graphics, logos, and software, are owned by Hello! Translate and Chat Voice or its licensors and are protected by copyright, trademark, and other intellectual property laws.',
              textColor,
            ),
            _buildListItem(context, 'You may not copy, modify, distribute, or create derivative works from the App’s content without prior written consent.', textColor, isSubItem: true),
            _buildListItem(context, 'You retain ownership of any content you input into the App (e.g., text or images for translation), but grant us a non-exclusive, worldwide, royalty-free license to process and display that content as necessary to provide the App’s services.', textColor, isSubItem: true),
            _buildDivider(),
            _buildSectionTitle(context, '4. User Responsibilities', textColor),
            _buildListItem(context, 'You are responsible for maintaining the confidentiality of any account credentials (if applicable).', textColor, isSubItem: true),
            _buildListItem(context, 'You agree to provide accurate information when using the App’s features, such as feedback or support requests.', textColor, isSubItem: true),
            _buildListItem(context, 'You are responsible for ensuring that your use of the App complies with all applicable laws.', textColor, isSubItem: true),
            _buildDivider(),
            _buildSectionTitle(context, '5. Termination', textColor),
            _buildBodyText(
              context,
              'We may suspend or terminate your access to the App at our discretion if you violate these Terms or engage in activities that harm the App or its users.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '6. Limitation of Liability', textColor),
            _buildBodyText(
              context,
              'The App is provided "as is" without warranties of any kind. We are not liable for any damages arising from your use of the App, including but not limited to inaccuracies in translations or data loss.',
              textColor,
            ),
            _buildDivider(),
            _buildSectionTitle(context, '7. Contact Us', textColor),
            _buildBodyText(
              context,
              'If you have any questions about these Terms, please contact us:',
              textColor,
            ),
            _buildListItem(context, 'Email: nsbsolutions2000@gmail.com', textColor, isSubItem: true),
            // _buildListItem(context, 'Gmail: sajjadirshad@gmail.com', textColor, isSubItem: true),
            _buildBodyText(
              context,
              '*Note: Emails listed here are for informational purposes. You may need to manually copy and paste them into your email client.*',
              textColor,
            ),
            const SizedBox(height: 16),
            _buildBodyText(
              context,
              'Thank you for using Hello! Translate and Chat Voice!',
              textColor,
            ),
          ],
        ),
      ),
    );
  }
}