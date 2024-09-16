import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'auth_view_model.dart';
import '../model/bike_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BikeViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<Bike> _bikes = [];
  List<Bike> get bikes => _bikes;

  Bike? _currentBike;
  Bike? get currentBike => _currentBike;

  File? _imageFile;
  File? get imageFile => _imageFile;

  Future<void> fetchUserBikes() async {
    try {
      await _firestore.collection('bikes').where('userId', isEqualTo: _auth.currentUser!.uid).get().then(
        (querySnapshot) {
          _bikes = querySnapshot.docs.map((doc) => Bike.fromMap(doc.data())).toList();
        },
      );
      notifyListeners();
    }catch (e) {
      print('Error fetching user bikes: $e');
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
        userId: _auth.currentUser!.uid,
        brand: _currentBike!.brand,
        model: _currentBike!.model,
        year: _currentBike!.year,
        type: _currentBike!.type,
        mileage: _currentBike!.mileage,
        imageUrl: imageUrl ?? _currentBike!.imageUrl,
        createdAt: DateTime.now(),
        lastUpdate: DateTime.now(),
      );

      // Add new bike to Firestore
      await _firestore.collection('bikes').doc().set(newBike.toMap());

      // Update local list
      _bikes.add(newBike);
      _currentBike = null;
      _imageFile = null;
      notifyListeners();
    } catch (e) {
      print('Error saving bike: $e');
    }
  }

  void updateCurrentBike({String? brand, String? model, int? year, String? type, int? mileage}) {
    if (_currentBike == null) {
      _currentBike = Bike(
        userId: _auth.currentUser!.uid,
        brand: brand ?? 'Unknown', 
        model: model ?? 'Unknown', 
        year: year ?? 0, 
        type: type ?? 'Unknown', 
        mileage: mileage ?? 0,
        createdAt: _currentBike?.createdAt ?? DateTime.now(),
        lastUpdate: DateTime.now()
        );
    } else {
      _currentBike = Bike(
        userId: _currentBike!.userId,
        brand: brand ?? _currentBike!.brand,
        model: model ?? _currentBike!.model,
        year: year ?? _currentBike!.year, 
        type: type ?? _currentBike!.type, 
        mileage: mileage ?? _currentBike!.mileage,
        imageUrl: _currentBike!.imageUrl,
        createdAt: _currentBike!.createdAt,
        lastUpdate: DateTime.now()
      );
    }
    notifyListeners();
  }
}