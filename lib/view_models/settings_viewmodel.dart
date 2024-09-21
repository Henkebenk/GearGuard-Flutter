import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsViewModel extends ChangeNotifier {
  static const String _localeKey = 'app_locale';
  late Locale _currentLocale;
  final List<Locale> _supportedLocales;
  SharedPreferences? _prefs;

  SettingsViewModel(this._supportedLocales) 
      : _currentLocale = Locale(WidgetsBinding.instance.window.locale.languageCode) {
    _initPrefs();
  }

  Locale get currentLocale => _currentLocale;
  List<Locale> get supportedLocales => _supportedLocales;

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();
  }

  void _loadFromPrefs() {
    String? savedLocale = _prefs?.getString(_localeKey);
    if (savedLocale != null && _supportedLocales.contains(Locale(savedLocale))) {
      _currentLocale = Locale(savedLocale);
    } else {
      _currentLocale = _getDefaultLocale();
    }
    notifyListeners();
  }

  Locale _getDefaultLocale() {
    final deviceLocale = Locale(WidgetsBinding.instance.window.locale.languageCode);
    return _supportedLocales.contains(deviceLocale) ? deviceLocale : _supportedLocales.first;
  }

  Future<void> _saveToPrefs() async {
    await _prefs?.setString(_localeKey, _currentLocale.languageCode);
  }

  void setLocale(Locale locale) {
    if (_currentLocale != locale && _supportedLocales.contains(locale)) {
      _currentLocale = locale;
      _saveToPrefs();
      notifyListeners();
    }
  }

  String getDisplayLanguage(Locale locale) {
    return locale.languageCode;
  }
}