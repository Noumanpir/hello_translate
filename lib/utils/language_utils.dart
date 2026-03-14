import 'dart:ui';

class LanguageUtils {
  static const Map<String, String> _languageMap = {
    'Afrikaans': 'af', 'Amharic': 'am', 'Arabic': 'ar', 'Assamese': 'as',
    'Azerbaijani': 'az', 'Belarusian': 'be', 'Bulgarian': 'bg', 'Bengali': 'bn',
    'Bosnian': 'bs', 'Catalan': 'ca', 'Czech': 'cs', 'Welsh': 'cy',
    'Danish': 'da', 'German': 'de', 'Greek': 'el', 'English': 'en',
    'Esperanto': 'eo', 'Spanish': 'es', 'Estonian': 'et', 'Basque': 'eu',
    'Persian': 'fa', 'Dari': 'fa_af', 'Finnish': 'fi', 'French': 'fr',
    'Irish': 'ga', 'Galician': 'gl', 'Gujarati': 'gu', 'Hausa': 'ha',
    'Hebrew': 'he', 'Hindi': 'hi', 'Croatian': 'hr', 'Hungarian': 'hu',
    'Armenian': 'hy', 'Indonesian': 'id', 'Igbo': 'ig', 'Icelandic': 'is',
    'Italian': 'it', 'Japanese': 'ja', 'Georgian': 'ka', 'Kazakh': 'kk',
    'Khmer': 'km', 'Kannada': 'kn', 'Korean': 'ko', 'Kurdish': 'ku',
    'Kyrgyz': 'ky', 'Lao': 'lo', 'Lithuanian': 'lt', 'Latvian': 'lv',
    'Macedonian': 'mk', 'Malayalam': 'ml', 'Mongolian': 'mn', 'Marathi': 'mr',
    'Malay': 'ms', 'Maltese': 'mt', 'Burmese': 'my', 'Nepali': 'ne',
    'Dutch': 'nl', 'Norwegian': 'no', 'Odia': 'or', 'Punjabi': 'pa',
    'Polish': 'pl', 'Pashto': 'ps', 'Portuguese': 'pt', 'Romanian': 'ro',
    'Russian': 'ru', 'Sinhala': 'si', 'Slovak': 'sk', 'Slovenian': 'sl',
    'Somali': 'so', 'Albanian': 'sq', 'Serbian': 'sr', 'Swahili': 'sw',
    'Swedish': 'sv', 'Tamil': 'ta', 'Telugu': 'te', 'Thai': 'th',
    'Tagalog': 'tl', 'Turkish': 'tr', 'Ukrainian': 'uk', 'Urdu': 'ur',
    'Uzbek': 'uz', 'Vietnamese': 'vi', 'Xhosa': 'xh', 'Yiddish': 'yi',
    'Yoruba': 'yo', 'Zulu': 'zu',
    'Breton': 'br', 'Corsican': 'co', 'Dzongkha': 'dz', 'Fula': 'ff',
    'Faroese': 'fo', 'Javanese': 'jv', 'Kalaallisut': 'kl', 'Samoan': 'sm',
    'Shona': 'sn', 'Sundanese': 'su', 'Tigrinya': 'ti', 'Tongan': 'to',
    'Uyghur': 'ug', 'Volapük': 'vo', 'Wolof': 'wo',
  };

  static String getTranslationCode(String language) {
    return _languageMap[language] ?? 'en';
  }

  static List<String> getSupportedLanguages() {
    return _languageMap.keys.toList();
  }

  static String getLanguageFromCode(String code) {
    return _languageMap.entries.firstWhere(
          (entry) => entry.value == code,
      orElse: () => const MapEntry('English', 'en'),
    ).key;
  }

  static String getScriptType(String language) {
    const scriptMap = {
      'Afrikaans': 'latin', 'Amharic': 'ethiopic', 'Arabic': 'arabic',
      'Assamese': 'bengali', 'Azerbaijani': 'latin', 'Belarusian': 'cyrillic',
      'Bulgarian': 'cyrillic', 'Bengali': 'bengali', 'Bosnian': 'latin',
      'Catalan': 'latin', 'Czech': 'latin', 'Welsh': 'latin', 'Danish': 'latin',
      'German': 'latin', 'Greek': 'greek', 'English': 'latin', 'Esperanto': 'latin',
      'Spanish': 'latin', 'Estonian': 'latin', 'Basque': 'latin', 'Persian': 'arabic',
      'Dari': 'arabic', 'Finnish': 'latin', 'French': 'latin', 'Irish': 'latin',
      'Galician': 'latin', 'Gujarati': 'gujarati', 'Hausa': 'latin', 'Hebrew': 'hebrew',
      'Hindi': 'devanagari', 'Croatian': 'latin', 'Hungarian': 'latin',
      'Armenian': 'armenian', 'Indonesian': 'latin', 'Igbo': 'latin',
      'Icelandic': 'latin', 'Italian': 'latin', 'Japanese': 'japanese',
      'Georgian': 'georgian', 'Kazakh': 'cyrillic', 'Khmer': 'khmer',
      'Kannada': 'kannada', 'Korean': 'korean', 'Kurdish': 'arabic',
      'Kyrgyz': 'cyrillic', 'Lao': 'lao', 'Lithuanian': 'latin', 'Latvian': 'latin',
      'Macedonian': 'cyrillic', 'Malayalam': 'malayalam', 'Mongolian': 'cyrillic',
      'Marathi': 'devanagari', 'Malay': 'latin', 'Maltese': 'latin',
      'Burmese': 'myanmar', 'Nepali': 'devanagari', 'Dutch': 'latin',
      'Norwegian': 'latin', 'Odia': 'odia', 'Punjabi': 'gurmukhi', 'Polish': 'latin',
      'Pashto': 'arabic', 'Portuguese': 'latin', 'Romanian': 'latin',
      'Russian': 'cyrillic', 'Sinhala': 'sinhala', 'Slovak': 'latin',
      'Slovenian': 'latin', 'Somali': 'latin', 'Albanian': 'latin',
      'Serbian': 'cyrillic', 'Swahili': 'latin', 'Swedish': 'latin',
      'Tamil': 'tamil', 'Telugu': 'telugu', 'Thai': 'thai', 'Tagalog': 'latin',
      'Turkish': 'latin', 'Ukrainian': 'cyrillic', 'Urdu': 'arabic', 'Uzbek': 'latin',
      'Vietnamese': 'latin', 'Xhosa': 'latin', 'Yiddish': 'hebrew', 'Yoruba': 'latin',
      'Zulu': 'latin', 'Breton': 'latin', 'Corsican': 'latin', 'Dzongkha': 'tibetan',
      'Fula': 'latin', 'Faroese': 'latin', 'Javanese': 'latin', 'Kalaallisut': 'latin',
      'Samoan': 'latin', 'Shona': 'latin', 'Sundanese': 'latin', 'Tigrinya': 'ethiopic',
      'Tongan': 'latin', 'Uyghur': 'arabic', 'Volapük': 'latin', 'Wolof': 'latin',
    };
    return scriptMap[language] ?? 'latin';
  }

  static Locale getLocale(String language) {
    final localeCode = getTranslationCode(language);
    if (localeCode.contains('_')) {
      final parts = localeCode.split('_');
      return Locale(parts[0], parts[1].toUpperCase());
    }
    return Locale(localeCode);
  }

  static String getLocaleCode(String language) {
    return getTranslationCode(language);
  }
}