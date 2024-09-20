import 'package:flutter/foundation.dart';
import '../models/bike_model.dart';

class BikeViewModel extends ChangeNotifier {
  // // final FirebaseService _firebaseService;
  // final String? _userId;
  // List<BikeModel> _bikes = [];
  // bool _isLoading = false;

  // BikeViewModel(this._userId) : _firebaseService = FirebaseService();

  // List<BikeModel> get bikes => _bikes;
  // bool get isLoading => _isLoading;

  // Future<void> loadBikes() async {
  //   if (_userId == null) return;

  //   _isLoading = true;
  //   notifyListeners();

  //   try {
  //     _bikes = await _firebaseService.getBikesForUser(_userId!);
  //   } catch (e) {
  //     print(e.toString());
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  // Future<void> addBike(BikeModel bike) async {
  //   if (_userId == null) return;

  //   try {
  //     await _firebaseService.addBike(_userId!, bike);
  //     _bikes.add(bike);
  //     notifyListeners();
  //   } catch (e) {
  //     print(e.toString());
  //   }
  // }
}