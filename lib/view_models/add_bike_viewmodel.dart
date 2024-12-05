import 'package:flutter/material.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class AddBikeViewmodel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AuthService authService;
  final BikeRepository bikeRepository;
  UserModel? _user;

  CroppedFile? _croppedImage;
  bool _isLoading = false;
  String _brand = '';
  String _model = '';
  int _year = 0;
  String _type = '';
  int _mileage = 0;
  bool _isStravaBike = false;

  AddBikeViewmodel({required this.authService, required this.bikeRepository}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  bool get isLoading => _isLoading;
  CroppedFile? get croppedImage => _croppedImage;

  void _onAuthStateChanged() {
    _user = authService.currentUser;
    notifyListeners();
  }

  void setBrand(String value) {
    _brand = value;
    notifyListeners();
  }

  void setModel(String value) {
    _model = value;
    notifyListeners();
  }

  void setYear(int value) {
    _year = value;
    notifyListeners();
  }

  void setType(String value) {
    _type = value;
    notifyListeners();
  }

  void setMileage(int value) {
    _mileage = value;
  }

  String? validateBrand(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.brand_empty;
    }
    return null;
  }

  String? validateModel(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.model_empty;
    }
    return null;
  }

  String? validateYear(BuildContext context, int? value) {
    if (value == null || value < 1800 || value > DateTime.now().year + 1) {
      return AppLocalizations.of(context)!.year_invalid;
    }
    return null;
  }

  String? validateType(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.type_empty;
    }
    return null;
  }

  String? validateMileage(BuildContext context, int? value) {
    if (value == null || value < 0) {
      return AppLocalizations.of(context)!.mileage_invalid;
    }
    return null;
  }

  Future<void> uploadBikePicture(
    BuildContext context,
  ) async {
    _isLoading = true;
    notifyListeners();
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null || !context.mounted) {
      _isLoading = false;
      notifyListeners();
      throw ();
    }

    _croppedImage = await ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 50,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: AppLocalizations.of(context)!.crop_image,
          toolbarColor: Theme.of(context).colorScheme.surface,
          toolbarWidgetColor: Theme.of(context).colorScheme.onSurface,
          activeControlsWidgetColor: Theme.of(context).colorScheme.primary,
          backgroundColor: Theme.of(context).colorScheme.surface,
          hideBottomControls: true,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
          ],
        ),
      ],
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addBike() async {
    if (_croppedImage == null) {
      throw ("Error");
    }

    String bikeId = DateTime.now().millisecondsSinceEpoch.toString();
    String imageUrl = await bikeRepository.addImage(
        _user!.uid, bikeId, _croppedImage!, 'bikes');

    DateTime currentTime = DateTime.now();

    await bikeRepository.createNewBike(bikeId, _user!.uid, _brand, _model,
        _year, _type, _mileage, imageUrl, _isStravaBike, currentTime);

    _croppedImage = null;
    notifyListeners();
  }
}
