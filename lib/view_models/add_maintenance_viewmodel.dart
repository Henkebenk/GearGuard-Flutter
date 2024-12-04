import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_model.dart';
import 'package:gearguard/models/maintenance_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AddMaintenanceViewmodel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AuthService authService;
  final BikeRepository bikeRepository;
  UserModel? _user;
  BikeModel? _currentBike;
  List<BikeModel> _bikes = [];
  bool _hasComponentError = false;

  String? get currentBikeId => _currentBike?.id;

  List<ComponentModel> _selectedComponents = [];
  DateTime _selectedDate = DateTime.now();
  int _distanceSinceService = 0;
  String _notes = "";

  DateTime get selectedDate => _selectedDate;
  List<ComponentModel> get selectedComponents => _selectedComponents;
  bool get hasComponentError => _hasComponentError;

  AddMaintenanceViewmodel(
      {required this.authService, required this.bikeRepository}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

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

  BikeModel? getCurrentBike(String bikeId) {
    String? oldBikeId = _currentBike?.id;
    _currentBike = _bikes.firstWhere(
      (bike) => bike.id == bikeId,
    );

    if (oldBikeId != null &&
        _currentBike != null &&
        _currentBike!.id != oldBikeId) {
      _selectedComponents.clear();
      _hasComponentError = false;
    }
    // notifyListeners();
    return _currentBike;
  }

  bool toggleComponent(ComponentModel component) {
    if (_selectedComponents.contains(component)) {
      _selectedComponents.removeAt(_selectedComponents.indexOf(component));
      notifyListeners();
      return false;
    } else {
      _selectedComponents.add(component);
      notifyListeners();
      return true;
    }
  }

  void setDistanceSinceService(int value) {
    _distanceSinceService = value;
  }

  String? validateDistanceSinceService(context) {
    if (_distanceSinceService == null) {
      return AppLocalizations.of(context)!.distance_invalid;
    }
    if (_distanceSinceService > _currentBike!.mileage) {
      return ("${AppLocalizations.of(context)!.last_service_invalid} (${_currentBike!.mileage})");
    }
    return null;
  }

  void setNotes(String value) {
    _notes = value;
  }

  String? validateNotes(context) {
    if (_notes.length > 400) {
      return AppLocalizations.of(context)!.notes_long;
    }
    return null;
  }

  bool validateComponents(context) {
    if (_selectedComponents.isEmpty) {
      _hasComponentError = true;
      notifyListeners();
      return false;
    } else {
      _hasComponentError = false;
      notifyListeners();
      return true;
    }
  }

  Future<void> setDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime(2015, 8),
        lastDate: DateTime.now());
    if (picked != null && picked != _selectedDate) {
      _selectedDate = picked;
      notifyListeners();
    }
  }

  Future<void> addMaintenance() async {
    print(_currentBike);
    DateTime currentTime = DateTime.now();
    int servicePerformedAt = _currentBike!.mileage - _distanceSinceService;

    for (ComponentModel component in _selectedComponents) {
      _currentBike!.components
          .firstWhere((comp) => comp.id == component.id)
          .lastService = _currentBike!.mileage - _distanceSinceService;
    }

    await bikeRepository.updateBike(_user!.uid, _currentBike!);

    MaintenanceModel newMaintenance = MaintenanceModel(
      id: currentTime.millisecondsSinceEpoch.toString(),
      bikeId: _currentBike!.id,
      notes: _notes,
      userId: _user!.uid,
      date: _selectedDate,
      components: _selectedComponents,
      atMileage: servicePerformedAt,
    );

    await bikeRepository.addMaintenance(newMaintenance);
    notifyListeners();
  }
}
