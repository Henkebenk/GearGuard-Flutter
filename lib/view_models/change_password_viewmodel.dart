import 'package:flutter/material.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Viewmodel for managing the "Change password" functionality
class ChangePasswordViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String _oldPassword = '';
  String _newPassword = '';

  // Constructor
  ChangePasswordViewmodel({required this.authService});

  // Setters
  void setOldPassword(String value) {
    _oldPassword = value;
    notifyListeners();
  }

  void setnewPassword(String value) {
    _newPassword = value;
    notifyListeners();
  }

  // Validation
  String? validateOldPassword(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.password_empty;
    }
    return null;
  }

  String? validateNewPassword(BuildContext context, String? value) {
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

      for (String error in errors) {
        output = "$output- $error\n";
      }

      return output;
    }
  }

  String? validateConfirmPassword(BuildContext context, String? value) {
    if (value != _newPassword) {
      return AppLocalizations.of(context)!.password_mismatch;
    }
    return null;
  }

  // Submit the new password
  Future<void> changePassword() async {
    await authService.updatePassword(_oldPassword, _newPassword);
  }
}
