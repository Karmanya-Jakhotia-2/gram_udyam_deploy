import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The three languages GramUdyam ships with.
/// Add more here (and matching .arb files + backend language codes) later.
enum AppLanguage {
  english('en', 'en-IN', 'English'),
  hindi('hi', 'hi-IN', 'हिंदी'),
  marathi('mr', 'mr-IN', 'मराठी');

  /// Two-letter code used by Flutter's Locale / ARB files.
  final String localeCode;

  /// BCP-47 region-tagged code used by speech/TTS engines & the backend
  /// (Sarvam, device STT/TTS all expect e.g. "hi-IN", not just "hi").
  final String speechCode;

  final String displayName;

  const AppLanguage(this.localeCode, this.speechCode, this.displayName);

  Locale get locale => Locale(localeCode);

  static AppLanguage fromLocaleCode(String code) {
    return AppLanguage.values.firstWhere(
      (l) => l.localeCode == code,
      orElse: () => AppLanguage.english,
    );
  }
}

class LocaleProvider extends ChangeNotifier {
  static const _prefsKey = 'gramudyam_language';

  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;
  Locale get locale => _language.locale;

  /// Call once at app startup (see main_integration_snippet.dart) before
  /// runApp, or wrap MaterialApp in a FutureBuilder — either works.
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved != null) {
      _language = AppLanguage.fromLocaleCode(saved);
    } else {
      // Fall back to device locale if it's one we support, else English.
      final deviceCode = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      _language = AppLanguage.values.any((l) => l.localeCode == deviceCode)
          ? AppLanguage.fromLocaleCode(deviceCode)
          : AppLanguage.english;
    }
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (lang == _language) return;
    _language = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, lang.localeCode);
  }
}
