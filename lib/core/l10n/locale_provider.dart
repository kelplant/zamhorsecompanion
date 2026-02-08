import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _localeKey = 'app_locale';

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  static const List<LocaleInfo> supportedLocales = [
    LocaleInfo(locale: Locale('en'), name: 'English', flag: '🇬🇧'),
    LocaleInfo(locale: Locale('fr'), name: 'Francais', flag: '🇫🇷'),
    LocaleInfo(locale: Locale('de'), name: 'Deutsch', flag: '🇩🇪'),
    LocaleInfo(locale: Locale('es'), name: 'Espanol', flag: '🇪🇸'),
    LocaleInfo(locale: Locale('pt'), name: 'Portugues', flag: '🇵🇹'),
    LocaleInfo(locale: Locale('bem'), name: 'Ichibemba', flag: '🇿🇲'),
    LocaleInfo(locale: Locale('ny'), name: 'Chinyanja', flag: '🇿🇲'),
  ];

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_localeKey);
    if (localeCode != null) {
      _locale = Locale(localeCode);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;

    _locale = locale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  String getCurrentLocaleName() {
    return supportedLocales
        .firstWhere(
          (l) => l.locale.languageCode == _locale.languageCode,
          orElse: () => supportedLocales.first,
        )
        .name;
  }
}

class LocaleInfo {
  final Locale locale;
  final String name;
  final String flag;

  const LocaleInfo({
    required this.locale,
    required this.name,
    required this.flag,
  });
}
