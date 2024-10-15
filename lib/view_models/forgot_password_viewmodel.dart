import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ForgotPasswordViewmodel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AuthService authService;
  String _email = '';

  ForgotPasswordViewmodel({required this.authService});

  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  String? validateEmail(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.email_empty;
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(context)!.email_wrong_format;
    }
    return null;
  }


  Future<void> sendPasswordResetMail() async {
    await authService.forgotPassword(_email);
  }
}
