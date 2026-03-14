import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageSelectionController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  // Full Language Map (Same as your original)
  final Map<String, String> _allLanguages = {
    'Afrikaans': 'af', 'Albanian': 'sq', 'Amharic': 'am', 'Arabic': 'ar',
    'Armenian': 'hy', 'Assamese': 'as', 'Azerbaijani': 'az', 'Basque': 'eu',
    'Belarusian': 'be', 'Bengali': 'bn', 'Bosnian': 'bs', 'Breton': 'br',
    'Bulgarian': 'bg', 'Burmese': 'my', 'Catalan': 'ca', 'Chinese (Simplified)': 'zh_cn',
    'Chinese (Traditional)': 'zh_tw', 'Corsican': 'co', 'Croatian': 'hr', 'Czech': 'cs',
    'Danish': 'da', 'Dari': 'fa_af', 'Dutch': 'nl', 'English': 'en', 'Esperanto': 'eo',
    'Estonian': 'et', 'Faroese': 'fo', 'Finnish': 'fi', 'French': 'fr', 'Fula': 'ff',
    'Galician': 'gl', 'Georgian': 'ka', 'German': 'de', 'Greek': 'el', 'Gujarati': 'gu',
    'Hausa': 'ha', 'Hebrew': 'he', 'Hindi': 'hi', 'Hungarian': 'hu', 'Icelandic': 'is',
    'Igbo': 'ig', 'Indonesian': 'id', 'Irish': 'ga', 'Italian': 'it', 'Japanese': 'ja',
    'Javanese': 'jv', 'Kalaallisut': 'kl', 'Kannada': 'kn', 'Kazakh': 'kk', 'Khmer': 'km',
    'Korean': 'ko', 'Kurdish': 'ku', 'Kyrgyz': 'ky', 'Lao': 'lo', 'Latvian': 'lv',
    'Lithuanian': 'lt', 'Macedonian': 'mk', 'Malay': 'ms', 'Malayalam': 'ml', 'Maltese': 'mt',
    'Marathi': 'mr', 'Mongolian': 'mn', 'Nepali': 'ne', 'Norwegian': 'no', 'Odia': 'or',
    'Pashto': 'ps', 'Persian': 'fa', 'Polish': 'pl', 'Portuguese': 'pt', 'Punjabi': 'pa',
    'Romanian': 'ro', 'Russian': 'ru', 'Samoan': 'sm', 'Serbian': 'sr', 'Shona': 'sn',
    'Sindhi': 'sd', 'Sinhala': 'si', 'Slovak': 'sk', 'Slovenian': 'sl', 'Somali': 'so',
    'Spanish': 'es', 'Sundanese': 'su', 'Swahili': 'sw', 'Swedish': 'sv', 'Tagalog': 'tl',
    'Tamil': 'ta', 'Telugu': 'te', 'Thai': 'th', 'Tigrinya': 'ti', 'Tongan': 'to',
    'Turkish': 'tr', 'Turkmen': 'tk', 'Ukrainian': 'uk', 'Urdu': 'ur', 'Uzbek': 'uz',
    'Vietnamese': 'vi', 'Volapük': 'vo', 'Welsh': 'cy', 'Wolof': 'wo', 'Xhosa': 'xh',
    'Yiddish': 'yi', 'Yoruba': 'yo', 'Zulu': 'zu',
  };

  // Reactive list for filtered results
  var filteredLanguages = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize with all languages sorted
    var sortedKeys = _allLanguages.keys.toList()..sort();
    filteredLanguages.assignAll(sortedKeys);

    // Listen to search changes
    searchController.addListener(() {
      filterLanguages(searchController.text);
    });
  }

  void filterLanguages(String query) {
    if (query.isEmpty) {
      var sortedKeys = _allLanguages.keys.toList()..sort();
      filteredLanguages.assignAll(sortedKeys);
    } else {
      var filtered = _allLanguages.keys
          .where((key) => key.toLowerCase().contains(query.toLowerCase()))
          .toList()
        ..sort();
      filteredLanguages.assignAll(filtered);
    }
  }

  void selectLanguage(String languageName) {
    // Return the selected language name to the previous screen
    Get.back(result: languageName);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}