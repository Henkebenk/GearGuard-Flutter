import 'package:flutter/material.dart';
import '../model/bike_model.dart';

class BikeViewModel extends ChangeNotifier{
  List<Bike> _bikes = [
    Bike(brand: "Trek", model: "Roscoe 7", mileage: 420, image: "roscoe7"),
    Bike(brand: "Trek", model: "FX Sport 6", mileage: 225, image: "fxsport6"),
  ];

  List<Bike> get bikes => _bikes;

  void addBike(String brand, String model, int mileage, String image) {
    _bikes.add(Bike(brand: brand, model: model, mileage: mileage, image:image));
    notifyListeners();
  }

  void fetchBikes() {
    _bikes = [
      Bike(brand: "Trek", model: "Roscoe 7", mileage: 420, image: "roscoe7"),
      Bike(brand: "Trek", model: "FX Sport 6", mileage: 225, image: "fxsport6"),
    ];
    notifyListeners();
  }
}