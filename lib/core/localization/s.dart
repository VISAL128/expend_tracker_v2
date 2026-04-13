// core/localization/s.dart
//
// Usage:
//   S.current.login      ← works for ANY key in en.json / km.json
//   S.current.newKey     ← just add to JSON, no Dart changes needed
//
// Load: await S.load(locale)  — called by delegate + LocaleProvider

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class S {
  S._(this._data);

  final Map<String, String> _data;

  // ── Singleton — returns dynamic so S.current.anyKey compiles ──────────────
  static S _instance = S._({});
  static dynamic get current => _instance;

  // ── Supported locales ──────────────────────────────────────────────────────
  static const supportedLocales = [
    Locale('km', 'KH'),
    Locale('en', 'US'),
  ];

  // ── Delegate ───────────────────────────────────────────────────────────────
  static const delegate = _SDelegate();

  // ── Load from JSON asset ───────────────────────────────────────────────────
  static Future<S> load(Locale locale) async {
    final lang    = locale.languageCode == 'en' ? 'en' : 'km';
    final jsonStr = await rootBundle.loadString('assets/l10n/$lang.json');
    final raw     = json.decode(jsonStr) as Map<String, dynamic>;
    _instance = S._(raw.map((k, v) => MapEntry(k, v.toString())));
    return _instance;
  }

  // ── Dynamic dot access: S.current.login ───────────────────────────────────
  // Handles any getter not explicitly defined on this class.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isGetter && invocation.positionalArguments.isEmpty) {
      final raw = invocation.memberName.toString(); // 'Symbol("login")'
      final key = raw.length > 9 ? raw.substring(8, raw.length - 2) : raw;
      return _data[key] ?? key;
    }
    return super.noSuchMethod(invocation);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Delegate
// ─────────────────────────────────────────────────────────────────────────────

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['km', 'en'].contains(locale.languageCode);

  @override
  Future<S> load(Locale locale) => S.load(locale);

  @override
  bool shouldReload(_SDelegate old) => false;
}
