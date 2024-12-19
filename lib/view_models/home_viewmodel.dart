import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';

/// Viewmodel for exposing user related details to home page
class HomeViewmodel extends ChangeNotifier {
  // Services and repositories
  final AuthService authService;
  final BikeRepository bikeRepository;

  // State
  List<BikeModel> _bikes = [];
  UserModel? _user;

  // Getters
  List<BikeModel> get bikes => _bikes;
  UserModel? get user => _user;

  // Constructor
  HomeViewmodel({required this.authService, required this.bikeRepository}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  // Listeners and Initialization
  void _onAuthStateChanged() {
    _user = authService.currentUser;
    if (user != null) {
      subscribeToBikes();
    } else if (user == null) {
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
}
