import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_category_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Viewmodel for managing the "Add component" functionality to a users bike
class AddComponentViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;
  final BikeRepository bikeRepository;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  UserModel? _user;
  BikeModel? _currentBike;
  List<BikeModel> _bikes = [];
  CroppedFile? _croppedImage;
  bool _isLoading = false;
  bool _showIntervalTip = false;
  ComponentCategoryModel? _category;
  String _brand = '';
  String _model = '';
  int _mileage = 0;
  int _serviceInterval = 0;
  int _lastService = 0;
  int _recommendedInterval = 0;
  bool _hasBeenServiced = false;
  String _lastServiceType = "never";

  // Getters
  int get recommendedInterval => _recommendedInterval;
  bool get showIntervalTip => _showIntervalTip;
  bool get hasBeenServiced => _hasBeenServiced;
  bool get isLoading => _isLoading;
  CroppedFile? get croppedImage => _croppedImage;
  String? get currentBikeId => _currentBike?.id;
  ComponentCategoryModel? get currentCategory => _category;

  // Constructor
  AddComponentViewmodel(
      {required this.authService, required this.bikeRepository}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  // Listeners and Initialization
  void _onAuthStateChanged() {
    _user = authService.currentUser;
    if (_user != null) {
      subscribeToBikes();
    } else {
      _bikes = [];
      notifyListeners();
    }
  }

  Future<void> subscribeToBikes() async {
    if (authService.currentUser != null) {
      bikeRepository
          .getUserBikeStream(authService.currentUser!.uid)
          .listen((bikes) {
        _bikes = bikes;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // Setters
  void setBrand(String value) {
    _brand = value;
    notifyListeners();
  }

  void setModel(String value) {
    _model = value;
    notifyListeners();
  }

  void setCategory(ComponentCategoryModel value) {
    _category = value;
    _recommendedInterval =
        bikeRepository.getRecommendedServiceInterval(_category!);
    notifyListeners();
  }

  void setLastServiceType(String value) {
    _lastServiceType = value;
    if (_lastServiceType == "never") {
      _hasBeenServiced = false;
      _lastService = _currentBike!.mileage;
    } else {
      _hasBeenServiced = true;
    }
    notifyListeners();
  }

  void setMileage(int value) {
    _mileage = value;
  }

  void setServiceInterval(int value) {
    _serviceInterval = value;
  }

  void setDinstanceSinceService(int value) {
    _lastService = value;
  }

  void setShowIntervalTip(bool value) {
    if (currentCategory != null) {
      _showIntervalTip = value;
    } else {
      _showIntervalTip = false;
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

  String? validateCategory(
      BuildContext context, ComponentCategoryModel? value) {
    if (value == null) {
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

  String? validateLastService(BuildContext context, int? value) {
    if ((hasBeenServiced == true && value == null) ||
        (hasBeenServiced == true && value! < 0)) {
      return AppLocalizations.of(context)!.mileage_invalid;
    }
    if (hasBeenServiced == true && value! > _currentBike!.mileage) {
      return ("${AppLocalizations.of(context)!.last_service_invalid} (${_currentBike!.mileage})");
    }
    if (hasBeenServiced == false && _currentBike != null) {
      _lastService = 0;
    }
    return null;
  }

  String? validateServiceInterval(BuildContext context, int? value) {
    if (value == null || value < 0) {
      return AppLocalizations.of(context)!
          .mileage_invalid; // TODO: CHANGE THIS TO SERVICE INTERVAL
    }
    return null;
  }

  // Utility methods
  BikeModel? fetchCurrentBike(String bikeId) {
    _currentBike = _bikes.firstWhere(
      (bike) => bike.id == bikeId,
    );
    notifyListeners();
    return _currentBike;
  }

  // Image handling
  Future<void> uploadComponentImage(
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
          toolbarTitle: "Crop image",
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

  // Adding component to firebase
  Future<void> addComponent() async {
    DateTime currentTime = DateTime.now();
    String? imageUrl;

    if (_croppedImage != null) {
      imageUrl = await bikeRepository.addImage(
          _user!.uid, _currentBike!.id, _croppedImage!, 'components');
    }

    final newComponent = ComponentModel(
      id: currentTime.microsecondsSinceEpoch.toString(),
      bikeId: _currentBike!.id,
      userId: _user!.uid,
      brand: _brand,
      model: _model,
      category: _category!,
      mileage: _mileage,
      lastService: _lastService,
      serviceInterval: _serviceInterval,
      imageUrl: imageUrl,
      createdAt: currentTime,
      lastUpdate: currentTime,
    );

    _currentBike!.components.add(newComponent);

    bikeRepository.updateBike(_user!.uid, _currentBike!);

    _croppedImage = null;
    _hasBeenServiced = false;
    notifyListeners();
  }
}
