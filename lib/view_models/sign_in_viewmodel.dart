import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Viewmodel for managing the signing in of users
class SignInViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';

  // Constructor
  SignInViewmodel({required this.authService});

  // Setters
  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    notifyListeners();
  }

  // Validation
  String? validateEmail(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.email_empty;
    }
    return null;
  }

  String? validatePassword(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.password_empty;
    }
    return null;
  }

  // Handle signing in via email or providers
  Future<void> signInWithEmail() async {
    await authService.signInWithEmail(_email, _password);
  }

  Future<void> signInWithGoogle() async {
    await authService.signInWithGoogle();
  }

  Future<void> signInWithFacebook() async {
    await authService.signInWithFacebook();
  }
}
