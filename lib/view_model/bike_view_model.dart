import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../model/bike_model.dart';

class BikeViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<Bike> _bikes = [];
  List<Bike> get bikes => _bikes;

  Bike? _currentBike;
  Bike? get currentBike => _currentBike;

  File? _imageFile;
  File? get imageFile => _imageFile;

  Future<void> fetchBikes() async {
    try {
      final snapshot = await _firestore.collection('bikes').get();
      _bikes = snapshot.docs.map((doc) => Bike.fromMap(doc.data())).toList();
      notifyListeners();
    } catch (e) {
      print('Error fetching bikes: $e');
    }
  }

  void setCurrentBike(Bike? bike) {
    _currentBike = bike;
    _imageFile = null;
    notifyListeners();
  }

  Future<void> pickImage() async {
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _imageFile = File(pickedFile.path);
      notifyListeners();
    }
  }

  Future<void> saveBike() async {
    if (_currentBike == null) return;

    try {
      String? imageUrl;
      if (_imageFile != null) {
        // Upload image to Firebase Cloud Storage
        final ref = _storage.ref().child('bike_images/${DateTime.now().toIso8601String()}.jpg');
        await ref.putFile(_imageFile!);
        imageUrl = await ref.getDownloadURL();
      }

      final newBike = Bike(
        brand: _currentBike!.brand,
        model: _currentBike!.model,
        mileage: _currentBike!.mileage,
        imageUrl: imageUrl ?? _currentBike!.imageUrl,
      );

      // Add new bike to Firestore
      await _firestore.collection('bikes').add(newBike.toMap());

      // Update local list
      _bikes.add(newBike);
      _currentBike = null;
      _imageFile = null;
      notifyListeners();
    } catch (e) {
      print('Error saving bike: $e');
    }
  }

  void updateCurrentBike({String? brand, String? model, int? mileage}) {
    if (_currentBike == null) {
      _currentBike = Bike(brand: brand ?? 'Unknown', model: model ?? 'Unknown', mileage: mileage ?? 0);
    } else {
      _currentBike = Bike(
        brand: brand ?? _currentBike!.brand,
        model: model ?? _currentBike!.model,
        mileage: mileage ?? _currentBike!.mileage,
        imageUrl: _currentBike!.imageUrl,
      );
    }
    notifyListeners();
  }
}