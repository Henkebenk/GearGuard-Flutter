import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/maintenance_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/repositories/maintenance_repository.dart';
import 'package:gearguard/services/auth_service.dart';

/// Viewmodel for presenting user-related data to the profile view
class ProfileViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;
  final BikeRepository bikeRepository;
  final MaintenanceRepository maintenanceRepository;

  // State
  List<BikeModel> _bikes = [];
  List<MaintenanceModel> _maintenances = [];
  UserModel? _user;

  // Getters
  List<BikeModel> get bikes => _bikes;
  List<MaintenanceModel> get maintenances => _maintenances;
  UserModel? get user => _user;

  // Constructor
  ProfileViewmodel(
      {required this.authService,
      required this.bikeRepository,
      required this.maintenanceRepository}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  // Listeners and Initialization
  void _onAuthStateChanged() {
    _user = authService.currentUser;
    if (user != null) {
      subscribeToBikes();
      subscribeToMaintenances();
    } else if (user == null) {
      _bikes = [];
      _maintenances = [];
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

  Future<void> subscribeToMaintenances() async {
    if (authService.currentUser != null) {
      maintenanceRepository
          .getUserMaintenanceStream(authService.currentUser!.uid)
          .listen((maintenances) {
        _maintenances = maintenances;
        notifyListeners();
      });
    }
    notifyListeners();
  }
}
