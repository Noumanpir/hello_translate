import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Translation {
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final String type; // 'text', 'ocr', 'offline', 'pdf'
  final DateTime timestamp;
  bool isFavorite;

  Translation({
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.type,
    required this.timestamp,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
    'sourceText': sourceText,
    'translatedText': translatedText,
    'sourceLanguage': sourceLanguage,
    'targetLanguage': targetLanguage,
    'type': type,
    'timestamp': timestamp.toIso8601String(),
    'isFavorite': isFavorite,
  };

  factory Translation.fromJson(Map<String, dynamic> json) => Translation(
    sourceText: json['sourceText'],
    translatedText: json['translatedText'],
    sourceLanguage: json['sourceLanguage'],
    targetLanguage: json['targetLanguage'],
    type: json['type'],
    timestamp: DateTime.parse(json['timestamp']),
    isFavorite: json['isFavorite'],
  );
}

class HistoryController extends GetxController {
  static const String _historyKey = 'translation_history';

  var history = <Translation>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyList = prefs.getStringList(_historyKey) ?? [];
      // Load and show newest first
      history.assignAll(
          historyList.map((item) => Translation.fromJson(jsonDecode(item))).toList().reversed.toList()
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveTranslation(Translation translation) async {
    history.insert(0, translation);
    await _persistHistory();
  }

  Future<void> toggleFavorite(Translation translation) async {
    final index = history.indexWhere((t) =>
    t.sourceText == translation.sourceText &&
        t.timestamp == translation.timestamp
    );

    if (index != -1) {
      var item = history[index];
      item.isFavorite = !item.isFavorite;
      history[index] = item;
      history.refresh();
      await _persistHistory();
    }
  }

  Future<void> clearHistory() async {
    history.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  Future<void> clearFavorites() async {
    for (var item in history) {
      item.isFavorite = false;
    }
    history.refresh();
    await _persistHistory();
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    // Save list (saving reversed back to original order is optional, simple dump is fine)
    final historyList = history.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList(_historyKey, historyList);
  }

  List<Translation> get favorites => history.where((t) => t.isFavorite).toList();
}