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
  bool get isConnectedToStrava => _isConnectedToStrava;
  Locale get currentLocale => _currentLocale;
  List<Locale> get supportedLocales => _supportedLocales;

  SettingsViewmodel({
    required List<Locale> supportedLocales,
    required AuthService authService,
    required StravaService stravaService,
  })  : _supportedLocales = supportedLocales,
        _authService = authService,
        _stravaService = stravaService {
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

  String getUserProviderId() {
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
    try {
      final token = await _stravaService.authenticate(
        [
          AuthenticationScope.profile_read_all,
          AuthenticationScope.read_all,
          AuthenticationScope.activity_read_all,
        ],
        "stravaflutter://redirect",
      );

      this.token = token;
      _isConnectedToStrava = true;

      print("Succesfully logged in!");
      var userBikes = _stravaService.getAthleteBikes();
      print("Number of user bikes: ${userBikes.length}");

      for (var bike in userBikes) {
        print("Bike name: ${bike.name}");
        print("Bike id: ${bike.id}");
        String bikeDistanceFull = bike.distance.toString();
        String bikeDistanceRounded =
            bikeDistanceFull.substring(0, bikeDistanceFull.length - 3);
        print("Bike mileage: ${bikeDistanceRounded}km, full: ${bike.distance}");
        // Print other bike properties as needed
      }

      notifyListeners();
    } catch (e) {
      print("Error connecting to Strava: $e");
      _isConnectedToStrava = false;
      notifyListeners();
    }
  }

  Future<void> disconnectStrava() async {
    if (!_isConnectedToStrava) return;

    try {
      _isLoading = true;
      _error = null;
      _isConnectedToStrava = false;
      notifyListeners();

      await _stravaService.deauthorize();
    } catch (e) {
      _error = "Failed to disconnect from Strava: ${e.toString()}";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
