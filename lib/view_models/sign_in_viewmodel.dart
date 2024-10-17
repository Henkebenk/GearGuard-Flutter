import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SignInViewmodel extends ChangeNotifier {
  // TODO: IMPLEMENT FOCUS NODE
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AuthService authService;
  String _email = '';
  String _password = '';

  SignInViewmodel({required this.authService});

  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    notifyListeners();
  }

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

  Future<void> signInWithEmail() async {
    print("Trying to log in with: $_email, $_password");
    await authService.signInWithEmail(_email, _password);
  }

  Future<void> signInWithGoogle() async {
    await authService.signInWithGoogle();
  }

  Future<void> signInWithFacebook() async {
    await authService.signInWithFacebook();
  }
}
