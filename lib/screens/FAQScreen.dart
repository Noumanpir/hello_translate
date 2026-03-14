import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[700]!;
    final secondaryTextColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[500]!;

    final faqs = [
      {
        'question': context.tr('What is Hello! Translate and Chat Voice?') ??
            'What is Hello! Translate and Chat Voice?',
        'answer': 'Hello! Translate and Chat Voice is a mobile application that allows you to translate text, images (via OCR), and (in future updates) voice inputs into multiple languages. It supports both online and offline translation, saves your translation history, and offers a PRO version with additional features.'
      },
      {
        'question': context.tr('How does the OCR feature work?') ?? 'How does the OCR feature work?',
        'answer': 'The Optical Character Recognition (OCR) feature lets you scan text from images using your device’s camera or gallery. The app extracts the text and translates it into your chosen target language. You can access this feature via the camera or image icons on the home screen.'
      },
      {
        'question': context.tr('What is offline mode, and how do I use it?') ??
            'What is offline mode, and how do I use it?',
        'answer': 'Offline mode allows you to translate text without an internet connection. To use it, toggle the offline mode switch on the home screen. The app will download the necessary language models for your selected source and target languages. Note that offline mode may support fewer languages than online mode.'
      },
      {
        'question': context.tr('What does the PRO version include?') ??
            'What does the PRO version include?',
        'answer': 'The PRO version includes unlimited translations, access to offline mode, an ad-free experience, and priority support. You can choose from a 7-day trial, monthly, or yearly plan via the Upgrade to PRO option in the Settings drawer.'
      },
      {
        'question': context.tr('How can I provide feedback?') ?? 'How can I provide feedback?',
        'answer': 'You can provide feedback by navigating to the Feedback option in the Settings drawer. Rate the app and share your comments to help us improve. Your feedback is greatly appreciated!'
      },
      {
        'question': context.tr('Is my data secure?') ?? 'Is my data secure?',
        'answer': 'Yes, your data is primarily stored locally on your device. Online translations are processed via secure third-party APIs. For more details, please review our Privacy Policy in the Settings drawer.'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr('FAQ') ?? 'FAQ',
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
              context.tr('Frequently Asked Questions') ?? 'Frequently Asked Questions',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),
            ...faqs.map((faq) => ExpansionTile(
              title: Text(
                faq['question']!,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    faq['answer']!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      color: textColor,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }
}