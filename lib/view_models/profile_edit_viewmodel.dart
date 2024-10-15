import 'package:flutter/material.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfileEditViewmodel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AuthService authService;
  String _newDisplayName = '';
  bool _isLoading = false;
  UserModel? _user;

  bool get isLoading => _isLoading;
  UserModel? get user => _user;

  ProfileEditViewmodel({required this.authService}){
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  void _onAuthStateChanged() {
    _user = authService.currentUser;
  }

  void setNewDisplayName(String value) {
    _newDisplayName = value;
    notifyListeners();
  }

  String? validateDisplayName(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.display_name_empty;
    }
    if (value.length < 3) {
      return AppLocalizations.of(context)!.display_name_short;
    }
    return null;
  }

  Future<void> uploadNewProfilePicture(BuildContext context,) async {
    _isLoading = true;
    notifyListeners();
    try {
      await authService.updateUserPhoto(context);
    } catch(e) {
      if(!context.mounted) {return;}
      return;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDisplayName() async {
    await authService.updateDisplayName(_newDisplayName);
  }
}
