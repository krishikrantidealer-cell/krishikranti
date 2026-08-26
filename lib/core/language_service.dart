import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:krishikranti/core/dynamic_translation_service.dart';
import 'package:krishikranti/core/network/http_service.dart';
import 'package:krishikranti/core/constants/api_constants.dart';

class LanguageService extends ChangeNotifier {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? languageCode = prefs.getString('language_code');
      debugPrint('[LanguageService] Loaded locale from preferences: $languageCode');
      if (languageCode != null) {
        _instance._locale = Locale(languageCode);
        _instance._syncTranslation(languageCode);
      }
    } catch (e) {
      debugPrint('[LanguageService] Error initializing locale: $e');
    }
  }

  Future<void> _syncTranslation(String languageCode) async {
    try {
      debugPrint('[LanguageService] Syncing translation service with: $languageCode');
      await DynamicTranslationService().onLocaleChanged(languageCode);
    } catch (e) {
      debugPrint('[LanguageService] Error syncing translation: $e');
    }
  }

  Future<void> _syncLanguageWithServer(String languageCode) async {
    try {
      await HttpService.patch(
        ApiConstants.profile,
        body: {'preferredLanguage': languageCode},
      );
      debugPrint('[LanguageService] Synced preferredLanguage ($languageCode) to server.');
    } catch (e) {
      debugPrint('[LanguageService] Could not sync language with server: $e');
    }
  }

  Future<void> setLocale(String languageCode) async {
    if (_locale.languageCode == languageCode) return;

    _locale = Locale(languageCode);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', languageCode);
      _syncTranslation(languageCode);
      _syncLanguageWithServer(languageCode);
    } catch (e) {
      debugPrint('[LanguageService] Error saving locale: $e');
    }
  }
}
