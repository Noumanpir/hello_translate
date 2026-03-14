import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class RateUsScreen extends StatefulWidget {
  const RateUsScreen({super.key});

  @override
  _RateUsScreenState createState() => _RateUsScreenState();
}

class _RateUsScreenState extends State<RateUsScreen> {
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();

  void _submitRating() {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('pleaseSelectRating') ?? 'Please select a rating')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('ratingSubmitted') ?? 'Thank you for your rating of $_rating stars!',
        ),
      ),
    );
    if (_rating >= 4) {
      // Placeholder for future URL launching logic
      // Example: launchUrl(Uri.parse('https://play.google.com/store/apps/details?id=com.yourcompany.hitranslate'));
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[700]!;
    final secondaryTextColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[500]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr('Feedback') ?? 'Rate Us',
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Rate Us') ?? 'How would you rate HiTranslate?',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.yellow[700],
                    size: 40,
                  ),
                  onPressed: () => setState(() => _rating = index + 1),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Feedback') ?? 'Tell us more (optional)',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: context.tr('Enter Feedback') ?? 'Your feedback helps us improve!',
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  color: secondaryTextColor,
                ),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: isDarkTheme ? Colors.grey[800] : Colors.grey[100],
              ),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                color: textColor,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitRating,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  context.tr('Submit') ?? 'Submit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}