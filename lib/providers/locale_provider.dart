// providers/locale_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_localizations.dart';

class LocaleProvider extends ChangeNotifier {
  static const _key = 'app_locale';

  Locale _locale = const Locale('km', 'KH');
  Locale get locale => _locale;
  bool get isKhmer => _locale.languageCode == 'km';

  LocaleProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key) ?? 'km';
    final locale = code == 'en'
        ? const Locale('en', 'US')
        : const Locale('km', 'KH');
    _locale = locale;
    AppLocalizations.setLocale(locale);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    AppLocalizations.setLocale(locale);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }

  Future<void> toggleLocale() async {
    final next = isKhmer
        ? const Locale('en', 'US')
        : const Locale('km', 'KH');
    await setLocale(next);
  }
}
