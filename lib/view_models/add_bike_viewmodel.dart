import 'package:flutter/material.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:gearguard/utils/round_down_kilometers.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:strava_client/strava_client.dart';

/// Viewmodel for managing the "Add bike" functionality
class AddBikeViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;
  final StravaService stravaService;
  final BikeRepository bikeRepository;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  UserModel? _user;
  CroppedFile? _croppedImage;
  bool _isLoading = false;
  bool _isStravaBikesVisible = false;
  String _brand = '';
  String _model = '';
  int _year = 0;
  String _type = '';
  int _mileage = 0;
  String _stravaBikeId = "";
  bool _isStravaBike = false;
  List<SummaryGear> _stravaUserBikes = [];

  // Controllers
  final TextEditingController mileageController = TextEditingController();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController modelController = TextEditingController();

  // Getters
  bool get isLoading => _isLoading;
  int get mileage => _mileage;
  bool get isStravaBike => _isStravaBike;
  String get stravaBikeId => _stravaBikeId;
  bool get isStravabikesVisible => _isStravaBikesVisible;
  List<SummaryGear> get stravaUserBikes => _stravaUserBikes;
  CroppedFile? get croppedImage => _croppedImage;

  // Constructor
  AddBikeViewmodel(
      {required this.authService,
      required this.bikeRepository,
      required this.stravaService}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();

    // Listeners for controllers to update state variablees
    mileageController.addListener(() {
      _mileage = int.tryParse(mileageController.text) ?? 0;
    });
    brandController.addListener(() {
      _brand = brandController.text;
    });
    modelController.addListener(() {
      _model = modelController.text;
    });
  }

  @override
  void dispose() {
    mileageController.dispose();
    brandController.dispose();
    modelController.dispose();
    authService.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  // Listeners and Initialization
  void _onAuthStateChanged() {
    _user = authService.currentUser;
    notifyListeners();
  }

  // Setters
  void setBrand(String value) {
    _brand = value;
    if (brandController.text != value.toString()) {
      brandController.text = value.toString();
    }
    notifyListeners();
  }

  void setModel(String value) {
    _model = value;
    if (modelController.text != value.toString()) {
      modelController.text = value.toString();
    }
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
    if (mileageController.text != value.toString()) {
      mileageController.text = value.toString();
    }
    notifyListeners();
  }

  // Validation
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

  // Exposing strava bikes to the view
  void toggleStravaBikes() {
    if (_isStravaBikesVisible) {
      _isStravaBikesVisible = false;
    } else {
      _stravaUserBikes = stravaService.getAthleteBikes();
      _isStravaBikesVisible = true;
    }
    notifyListeners();
  }

  void populateStravaBikeData(SummaryGear bike) {
    if (_isStravaBike && _stravaBikeId == bike.id) {
      clearStravaBikeData();
      return;
    }

    _isStravaBike = true;
    _stravaBikeId = bike.id;
    notifyListeners();
    setMileage(roundDownKilometers(bike.distance));
    int spaceIndex = bike.name.indexOf(" ");
    if (spaceIndex != -1) {
      setBrand(bike.name.substring(0, spaceIndex));
      setModel(bike.name.substring(spaceIndex + 1));
    } else {
      setBrand(bike.name);
    }
  }

  void clearStravaBikeData() {
    _isStravaBike = false;
    _stravaBikeId = "";
    notifyListeners();
  }

  // Image handling
  Future<void> loadBikeImage(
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

  // Adding bike to firebase
  Future<void> addBike() async {
    if (_croppedImage == null) {
      throw ("Error");
    }

    String bikeId = _stravaBikeId != ""
        ? _stravaBikeId
        : DateTime.now().millisecondsSinceEpoch.toString();
    String imageUrl = await bikeRepository.addImage(
        _user!.uid, bikeId, _croppedImage!, 'bikes');

    DateTime currentTime = DateTime.now();

    await bikeRepository.createNewBike(bikeId, _user!.uid, _brand, _model,
        _year, _type, _mileage, imageUrl, _isStravaBike, currentTime);

    _croppedImage = null;
    notifyListeners();
  }
}
