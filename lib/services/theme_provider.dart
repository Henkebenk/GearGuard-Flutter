import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _key = "is_dark_mode";
  bool _isDarkMode;
  SharedPreferences? _prefs;

  ThemeProvider()
      : _isDarkMode =
            PlatformDispatcher.instance.platformBrightness == Brightness.dark {
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();
  }

  void _loadFromPrefs() {
    _isDarkMode = _prefs?.getBool(_key) ?? _isDarkMode;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    await _prefs?.setBool(_key, _isDarkMode);
  }

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveToPrefs();
    notifyListeners();
  }

  ThemeData get lightTheme {
    return ThemeData(
      textTheme: GoogleFonts.varelaRoundTextTheme(
        ThemeData.light().textTheme,
      ),
      // fontFamily: 'Montserrat',
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.light,
      ),
      primarySwatch: Colors.green,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      cardTheme: CardTheme(
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(24.0),
          ),
        ),
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      textTheme: GoogleFonts.varelaRoundTextTheme(
        ThemeData.dark().textTheme,
      ),
      // fontFamily: 'Montserrat',
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      ),
      primarySwatch: Colors.green,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      cardTheme: CardTheme(
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(24.0),
          ),
        ),
      ),
    );
  }
}
