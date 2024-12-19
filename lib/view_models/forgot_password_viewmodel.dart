import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Viewmodel for managing the "Reset password" funtionality
class ForgotPasswordViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String _email = '';

  // Constructor
  ForgotPasswordViewmodel({required this.authService});

  // Setters
  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  // Validation
  String? validateEmail(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.email_empty;
    }

    // Use regex to ensure a correctly formatted email is entered
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(context)!.email_wrong_format;
    }
    return null;
  }

  // Send the password reset email
  Future<void> sendPasswordResetMail() async {
    await authService.forgotPassword(_email);
  }
}
