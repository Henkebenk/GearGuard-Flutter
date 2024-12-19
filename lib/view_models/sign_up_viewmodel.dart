import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Viewmodel for managing the signing up process
class SignUpViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String _displayName = '';
  String _email = '';
  String _password = '';

  // Constructor
  SignUpViewmodel({required this.authService});

  // Setters
  void setDisplayName(String value) {
    _displayName = value;
    notifyListeners();
  }

  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    notifyListeners();
  }

  // Validation
  String? validateDisplayName(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.display_name_empty;
    }
    if (value.length < 3) {
      return AppLocalizations.of(context)!.display_name_short;
    }
    return null;
  }

  String? validateEmail(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.email_empty;
    }

    // Using regex to ensure a valid email format
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(context)!.email_wrong_format;
    }
    return null;
  }

  String? validatePassword(BuildContext context, String? value) {
    List<String> errors = [];

    // Using regex to ensure a strong password
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.password_empty;
    }
    if (value.length < 8) {
      errors.add(AppLocalizations.of(context)!.password_short);
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      errors.add(AppLocalizations.of(context)!.password_contain_uppercase);
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      errors.add(AppLocalizations.of(context)!.password_contain_lowercase);
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      errors.add(AppLocalizations.of(context)!.password_contain_number);
    }
    if (!value.contains(RegExp(r'[!@#$%^&*()_\-,.?":{}|<>]'))) {
      errors.add(AppLocalizations.of(context)!.password_contain_special_char);
    }

    if (errors.isEmpty) {
      return null;
    } else {
      String output = '';

      // Append all errors so they appear ontop of eachother
      for (String error in errors) {
        output = "$output- $error\n";
      }

      return output;
    }
  }

  String? validateConfirmPassword(BuildContext context, String? value) {
    if (value != _password) {
      return AppLocalizations.of(context)!.password_mismatch;
    }
    return null;
  }

  // Try to sign up
  Future<void> signUp() async {
    await authService.signUpWithEmail(_email, _password, _displayName);
  }
}
