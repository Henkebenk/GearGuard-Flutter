import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class BikeViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _authService;
  String? _userId;
  List<BikeModel> _bikes = [];
  BikeModel? _currentBike;
  bool _isLoading = false;

  //
  BikeViewModel(this._authService) {
    _authService.addListener(_onAuthStateChanged);
    _onAuthStateChanged();
  }

  List<BikeModel> get bikes => _bikes;
  BikeModel get currentBike => _currentBike!;
  bool get isLoading => _isLoading;

  void _onAuthStateChanged() {
    final user = _authService.currentUser;
    if (user != null && user.uid != _userId) {
      _userId = user.uid;
      loadBikes();
    } else if (user == null && _userId != null) {
      _userId = null;
      _bikes = [];
      notifyListeners();
    }
  }

  void setCurrentBike(bikeId) {
    try {
      _currentBike = _bikes.firstWhere((bike) => bike.bikeId == bikeId);
    } catch (e) {
      print("No bike found by ID!");
    }
  }

  Future<void> loadBikes() async {
    if (_userId == null) return;

    _isLoading = true;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('bikes')
          .get()
          .then(
        (querySnapshot) {
          _bikes = querySnapshot.docs
              .map((doc) => BikeModel.fromMap(doc.data()))
              .toList();
        },
      );
    } catch (e) {
      print(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> uploadBikePicture(CroppedFile croppedImage) async  {
    try {
      User? user = _auth.currentUser;

      if (user != null) {
        //Upload sent in image
        final userId = user.uid;
        final storage = FirebaseStorage.instance;
        final storageRef = storage.ref().child('user_images').child(userId);
        final imageRef = storageRef.child('${DateTime.now().millisecondsSinceEpoch}');
        final imageBytes = await croppedImage.readAsBytes();
        await imageRef.putData(imageBytes);

        // Get url of uploaded image and update user photoUrl
        var imageUrl = await imageRef.getDownloadURL();
        print('-------------------------------------- Image url: $imageUrl');

        return imageUrl;

        // Reload firebaseUser object and update local model
        // await user.reload();
        // _updateUserModel(_auth.currentUser);
      } else {
        print("No user is currently signed in");
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<CroppedFile?> loadBikePicture(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return null;
    if (!context.mounted) return null;

    try {
      final croppedImage = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 50,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: "Crop image",
            toolbarColor: Theme.of(context).colorScheme.surface,
            toolbarWidgetColor: Theme.of(context).colorScheme.onSurface,
            activeControlsWidgetColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Theme.of(context).colorScheme.surface,
            hideBottomControls: true,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
            ],
          ),
        ],
      );
      return croppedImage!;
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addBike(String brand, String model, int year, String type,
      int mileage, String imageUrl) async {
    if (_userId == null) return;

    try {
      DateTime currentTime = DateTime.now();
      BikeModel newBike = BikeModel(
          bikeId: DateTime.now().millisecondsSinceEpoch,
          userId: _userId!,
          brand: brand,
          model: model,
          year: year,
          type: type,
          mileage: mileage,
          imageUrl: imageUrl,
          createdAt: currentTime,
          lastUpdate: currentTime);

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('bikes')
          .add(newBike.toMap());
      _bikes.add(newBike);
      notifyListeners();
    } catch (e) {
      print(e.toString());
    }
  }
}
