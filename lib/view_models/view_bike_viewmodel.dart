import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';

class ViewBikeViewmodel extends ChangeNotifier {
  final BikeRepository bikeRepository;
  final AuthService authService;
  List<BikeModel> _bikes = [];
  UserModel? _user;
  BikeModel? _currentBike;

  BikeModel? get currentBike => _currentBike;
  UserModel? get user => _user;

  ViewBikeViewmodel({required this.bikeRepository, required this.authService}) {
    authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  void _onAuthStateChanged() {
    _user = authService.currentUser;
    if (user != null) {
      subscribeToBikes();
    } else {
      _bikes = [];
      notifyListeners();
    }
  }

  Future<void> subscribeToBikes() async {
    if (authService.currentUser != null) {
      bikeRepository.getUserBikeStream(authService.currentUser!.uid).listen((bikes) {
        _bikes = bikes;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  BikeModel? getCurrentBike(String bikeId) {
    _currentBike = _bikes.firstWhere(
      (bike) => bike.id == bikeId,
    );
    // notifyListeners();
    return _currentBike;
  }

  deleteBike(){
    bikeRepository.deleteBike(_user!.uid, _currentBike!.id);
    clearCurrentBike();
  }

  void clearCurrentBike() {
    _currentBike = null;
    notifyListeners();
  }
}