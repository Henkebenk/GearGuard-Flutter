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
  final TextEditingController _textEditingController = TextEditingController();

  ViewBikeViewmodel({required this.bikeRepository, required this.authService}) {
    authService.addListener(_onAuthStateChanged);
    _textEditingController.text = "0";
    _onAuthStateChanged();
  }

  @override
  void dispose() {
    authService.removeListener(_onAuthStateChanged);
    _textEditingController.dispose();
    super.dispose();
  }

  BikeModel? get currentBike => _currentBike;
  UserModel? get user => _user;
  TextEditingController get textEditingController => _textEditingController;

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

  Future<void> logMileage() async {
    int mileage = int.tryParse(_textEditingController.text) ?? 0;
    if (mileage > 0) {
      print("Tried to update mileage: ${_textEditingController.text}km");
      BikeModel updatedBike = BikeModel(
          id: _currentBike!.id,
          userId: _currentBike!.userId,
          brand: _currentBike!.brand,
          model: _currentBike!.model,
          imageUrl: _currentBike!.imageUrl,
          year: _currentBike!.year,
          type: _currentBike!.type,
          mileage: _currentBike!.mileage + mileage,
          createdAt: _currentBike!.createdAt,
          isStravaBike: _currentBike!.isStravaBike,
          lastUpdate: DateTime.now(),
          components: _currentBike!.components);
      await bikeRepository.updateBike(_currentBike!.userId, updatedBike);
      textEditingController.text = "0";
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
}
