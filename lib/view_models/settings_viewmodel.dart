import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strava_client/strava_client.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:gearguard/services/strava_auth_service.dart';

class SettingsViewmodel extends ChangeNotifier {
  static const String _localeKey = 'app_locale';

  final AuthService _authService;
  final StravaAuthService _stravaAuthService;
  final List<Locale> _supportedLocales;

  late Locale _currentLocale;
  bool _isLoading = false;
  String? _error;
  SharedPreferences? _prefs;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isStravaConnected => _stravaAuthService.isAuthenticated;
  Locale get currentLocale => _currentLocale;
  List<Locale> get supportedLocales => _supportedLocales;

  SettingsViewmodel({
    required List<Locale> supportedLocales,
    required AuthService authService,
    required StravaAuthService stravaAuthService,
  })  : _supportedLocales = supportedLocales,
        _authService = authService,
        _stravaAuthService = stravaAuthService {
    _currentLocale = Locale(WidgetsBinding.instance.window.locale.languageCode);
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
    final deviceLocale =
        Locale(WidgetsBinding.instance.window.locale.languageCode);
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

  String getUserProviderId() {
    return _authService.getUserProviderId();
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      if (isStravaConnected) {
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

  Future<void> connectStrava() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final token = await _stravaAuthService.authenticate(
        "stravaflutter://redirect",
      );

      if (token != null) {
        print('✅ Successfully connected to Strava');
      } else {
        print('❌ Failed to get token from Strava');
        _error = 'Failed to connect to Strava: No token received';
      }
    } catch (e) {
      if (e is Fault) {
        _error = 'Strava Error: ${e.message}';
      } else {
        _error = 'Error connecting to Strava: $e';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> disconnectStrava() async {
    if (!isStravaConnected) return;

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _stravaAuthService.deauthorize();
    } catch (e) {
      _error = "Failed to disconnect from Strava: ${e.toString()}";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
