import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:gearguard/utils/round_down_kilometers.dart';
import 'package:strava_client/strava_client.dart';

/// Viewmodel for managing the presentation and interaction of a users bike
class ViewBikeViewmodel extends ChangeNotifier {
  // Services and repositories
  final BikeRepository bikeRepository;
  final StravaService stravaService;
  final AuthService authService;

  // State
  List<BikeModel> _bikes = [];
  UserModel? _user;
  BikeModel? _currentBike;
  List<SummaryGear> _stravaUserBikes = [];
  int _distanceToBeLogged = 0;

  // Controllers
  final TextEditingController distanceController = TextEditingController();

  // Getters
  BikeModel? get currentBike => _currentBike;
  UserModel? get user => _user;
  TextEditingController get textEditingController => distanceController;

  // Constructor
  ViewBikeViewmodel(
      {required this.bikeRepository,
      required this.authService,
      required this.stravaService}) {
    authService.addListener(_onAuthStateChanged);
    distanceController.addListener(() {
      _distanceToBeLogged = int.tryParse(distanceController.text) ?? 0;
    });
    distanceController.text = "0";
    _onAuthStateChanged();
  }

  @override
  void dispose() {
    authService.removeListener(_onAuthStateChanged);
    distanceController.dispose();
    super.dispose();
  }

  // Listeners and Initialization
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
      bikeRepository
          .getUserBikeStream(authService.currentUser!.uid)
          .listen((bikes) {
        _bikes = bikes;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // Utility methods
  BikeModel? getCurrentBike(String bikeId) {
    _currentBike = _bikes.firstWhere((bike) => bike.id == bikeId);
    return _currentBike;
  }

  void incrementMileage() {
    final currentText = textEditingController.text.trim();
    final currentNumber = int.tryParse(currentText) ?? 0;
    textEditingController.text = (currentNumber + 1).toString();
    notifyListeners();
  }

  void decrementMileage() {
    final currentText = textEditingController.text.trim();
    final currentNumber = int.tryParse(currentText) ?? 0;
    if (currentNumber > 0) {
      textEditingController.text = (currentNumber - 1).toString();
      notifyListeners();
    }
  }

  void deleteBike() {
    if (_user != null && _currentBike != null) {
      bikeRepository.deleteBike(_user!.uid, _currentBike!.id);
      clearCurrentBike();
    }
  }

  void clearCurrentBike() {
    _currentBike = null;
    notifyListeners();
  }

  // Append the entered distance to the currents bike distance
  Future<void> logMileage() async {
    if (_distanceToBeLogged > 0) {
      BikeModel updatedBike = BikeModel(
          id: _currentBike!.id,
          userId: _currentBike!.userId,
          brand: _currentBike!.brand,
          model: _currentBike!.model,
          imageUrl: _currentBike!.imageUrl,
          year: _currentBike!.year,
          type: _currentBike!.type,
          mileage: _currentBike!.mileage + _distanceToBeLogged,
          createdAt: _currentBike!.createdAt,
          isStravaBike: _currentBike!.isStravaBike,
          lastUpdate: DateTime.now(),
          components: _currentBike!.components);
      await bikeRepository.updateBike(_currentBike!.userId, updatedBike);
      textEditingController.text = "0";
      notifyListeners();
    }
  }

  // Manually update the current bikes distance with data from strava
  Future<void> syncDinstanceWithStrava() async {
    if (!currentBike!.isStravaBike) {
      return;
    }
    _stravaUserBikes = stravaService.getAthleteBikes();
    SummaryGear bike = _stravaUserBikes.firstWhere(
        (stravaBike) => stravaBike.id == _currentBike!.id,
        orElse: () =>
            throw ("Bike with id ${currentBike!.id} was not found on your strava account"));
    int distance = roundDownKilometers(bike.distance);
    _distanceToBeLogged = (distance - currentBike!.mileage);
    await logMileage();
  }
}
