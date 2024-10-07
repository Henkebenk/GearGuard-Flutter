import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsViewmodel extends ChangeNotifier {
  static const String _localeKey = 'app_locale';
  late Locale _currentLocale;
  final List<Locale> supportedLocale;
  final AuthService authService;
  SharedPreferences? _prefs;

  SettingsViewmodel({required this.supportedLocale, required this.authService}) 
      : _currentLocale = Locale(WidgetsBinding.instance.window.locale.languageCode) {
    _initPrefs();
  }

  Locale get currentLocale => _currentLocale;
  List<Locale> get supportedLocales => supportedLocale;

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();
  }

  void _loadFromPrefs() {
    String? savedLocale = _prefs?.getString(_localeKey);
    if (savedLocale != null && supportedLocale.contains(Locale(savedLocale))) {
      _currentLocale = Locale(savedLocale);
    } else {
      _currentLocale = _getDefaultLocale();
    }
    notifyListeners();
  }

  Locale _getDefaultLocale() {
    final deviceLocale = Locale(WidgetsBinding.instance.window.locale.languageCode);
    return supportedLocale.contains(deviceLocale) ? deviceLocale : supportedLocale.first;
  }

  Future<void> _saveToPrefs() async {
    await _prefs?.setString(_localeKey, _currentLocale.languageCode);
  }

  void setLocale(Locale locale) {
    if (_currentLocale != locale && supportedLocale.contains(locale)) {
      _currentLocale = locale;
      _saveToPrefs();
      notifyListeners();
    }
  }

  String getDisplayLanguage(Locale locale) {
    return locale.languageCode;
  }

  String getUserProviderId() {
    return authService.getUserProviderId();
  }

  Future<void> signOut() async {
    await authService.signOut();
  }
}