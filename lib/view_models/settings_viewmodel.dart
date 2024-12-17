import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strava_client/strava_client.dart';
import 'package:gearguard/services/auth_service.dart';

class SettingsViewmodel extends ChangeNotifier {
  static const String _localeKey = 'app_locale';

  final AuthService _authService;
  final List<Locale> _supportedLocales;
  final StravaService _stravaService;

  late Locale _currentLocale;
  bool _isConnectedToStrava = false;
  bool _isLoading = false;
  String? _error;
  SharedPreferences? _prefs;
  TokenResponse? token;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isConnectedToStrava => _stravaService.isAuthenticatedWithStrava;
  Locale get currentLocale => _currentLocale;
  List<Locale> get supportedLocales => _supportedLocales;

  SettingsViewmodel({
    required List<Locale> supportedLocales,
    required AuthService authService,
    required StravaService stravaService,
  })  : _supportedLocales = supportedLocales,
        _authService = authService,
        _stravaService = stravaService {
    _currentLocale = Locale(PlatformDispatcher.instance.locale.languageCode);
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();
  }

  void _loadFromPrefs() {
    String? savedLocale = _prefs?.getString(_localeKey);
    if (savedLocale != null &&
        _supportedLocales.contains(Locale(savedLocale))) {
      _currentLocale = Locale(savedLocale);
    } else {
      _currentLocale = _getDefaultLocale();
    }
    notifyListeners();
  }

  Locale _getDefaultLocale() {
    final deviceLocale = PlatformDispatcher.instance.locale;
    return _supportedLocales.contains(deviceLocale)
        ? deviceLocale
        : _supportedLocales.first;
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

  String? getUserProviderId() {
    if (_authService.currentUser == null) return null;
    return _authService.getUserProviderId();
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      if (_isConnectedToStrava) {
        await disconnectStrava();
      }

      await _authService.signOut();
    } catch (e) {
      _error = "Failed to sign out: ${e.toString()}";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

//   _____   _______   _____             __      __
//  / ____| |__   __| |  __ \      /\    \ \    / /    /\
// | (___      | |    | |__) |    /  \    \ \  / /    /  \
//  \___ \     | |    |  _  /    / /\ \    \ \/ /    / /\ \
//  ____) |    | |    | | \ \   / ____ \    \  /    / ____ \
// |_____/     |_|    |_|  \_\ /_/    \_\    \/    /_/    \_\

  Future<void> connectStrava() async {
    _isLoading = true;
    notifyListeners();

    await _stravaService.connectToStrava();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> disconnectStrava() async {
    _isLoading = true;
    notifyListeners();

    await _stravaService.disconnectFromStrava();

    _isLoading = false;
    notifyListeners();
  }
}
