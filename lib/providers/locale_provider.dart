import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier());

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('ar')) {
    _load();
  }

  LocaleNotifier.preloaded(Locale locale) : super(locale);

  static const storageKey = 'app_locale';
  static const supportedCodes = [
    'ar',
    'en',
    'fr',
    'es',
    'de',
    'it',
    'tr',
    'pt',
    'zh',
    'ko',
    'ja',
    'ru',
    'id',
    'hi',
    'vi',
  ];
  bool _loaded = false;

  /// Saved preference from settings wins; otherwise follow the device language.
  static Locale resolveInitialLocale(String? savedCode, Locale systemLocale) {
    if (savedCode != null && supportedCodes.contains(savedCode)) {
      return localeFromCode(savedCode);
    }
    final systemCode = normalizeSystemLanguageCode(systemLocale);
    if (supportedCodes.contains(systemCode)) {
      return localeFromCode(systemCode);
    }
    return const Locale('en');
  }

  static String normalizeSystemLanguageCode(Locale locale) {
    final code = locale.languageCode.toLowerCase();
    // Legacy Android code for Indonesian.
    if (code == 'in') return 'id';
    return code;
  }

  static Locale localeFromCode(String? code) {
    switch (code) {
      case 'en':
        return const Locale('en');
      case 'fr':
        return const Locale('fr');
      case 'es':
        return const Locale('es');
      case 'de':
        return const Locale('de');
      case 'it':
        return const Locale('it');
      case 'tr':
        return const Locale('tr');
      case 'pt':
        return const Locale('pt');
      case 'zh':
        return const Locale('zh');
      case 'ko':
        return const Locale('ko');
      case 'ja':
        return const Locale('ja');
      case 'ru':
        return const Locale('ru');
      case 'id':
        return const Locale('id');
      case 'hi':
        return const Locale('hi');
      case 'vi':
        return const Locale('vi');
      default:
        return const Locale('ar');
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(storageKey);
    final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
    state = resolveInitialLocale(code, systemLocale);
    _loaded = true;
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await _load();
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, locale.languageCode);
    _loaded = true;
  }

  Future<void> cycleLocale() async {
    final index = supportedCodes.indexOf(state.languageCode);
    final nextCode = supportedCodes[(index + 1) % supportedCodes.length];
    await setLocale(Locale(nextCode));
  }
}
