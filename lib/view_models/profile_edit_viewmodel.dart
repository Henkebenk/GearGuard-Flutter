import 'package:flutter/material.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/utils/crop_image_config.dart';

/// Viewmodel for updating profile information
class ProfileEditViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String _newDisplayName = '';
  bool _isLoading = false;
  UserModel? _user;

  // Getters
  bool get isLoading => _isLoading;
  UserModel? get user => _user;

  // Constructor
  ProfileEditViewmodel({required this.authService}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  // Listeners and Initialization
  void _onAuthStateChanged() {
    _user = authService.currentUser;
  }

  void setNewDisplayName(String value) {
    _newDisplayName = value;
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

  // Uploading new profile image to firebase
  Future<void> uploadNewProfileImage(
    BuildContext context,
  ) async {
    final config = CropImageConfig(
      toolbarTitle: "Crop image",
      toolbarColor: Theme.of(context).colorScheme.surface,
      toolbarWidgetColor: Theme.of(context).colorScheme.onSurface,
      activeControlsWidgetColor: Theme.of(context).colorScheme.primary,
      backgroundColor: Theme.of(context).colorScheme.surface,
    );
    _isLoading = true;
    notifyListeners();
    try {
      await authService.updateUserPhoto(config);
    } catch (e) {
      if (!context.mounted) {
        return;
      }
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
