// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:gearguard/models/bike_model.dart';
// import 'package:gearguard/repositories/bike_repository.dart';
// import 'package:gearguard/services/auth_service.dart';
// import 'package:image_cropper/image_cropper.dart';
// import 'package:image_picker/image_picker.dart';

// class BikeViewmodel extends ChangeNotifier {
//   final AuthService _authService;
//   final BikeRepository _bikeRepository;
//   List<BikeModel> _bikes = [];
//   BikeModel? _currentBike;
//   bool _isLoading = false;

//   BikeViewmodel(this._authService, this._bikeRepository) {
//     _authService.addListener(_onAuthStateChanged);
//     _onAuthStateChanged();
//   }

//   List<BikeModel> get bikes => _bikes;
//   BikeModel get currentBike => _currentBike!;
//   bool get isLoading => _isLoading;

//   void _onAuthStateChanged() {
//     final user = _authService.currentUser;
//     if (user != null) {
//       loadBikes();
//     } else if (user == null) {
//       _bikes = [];
//       notifyListeners();
//     }
//   }

//   void setCurrentBike(bikeId) {
//     try {
//       _currentBike = _bikes.firstWhere((bike) => bike.id == bikeId);
//     } catch (e) {
//       print("No bike found by ID!");
//     }
//   }

//   Future<void> loadBikes() async {
//     try {
//       _bikes = await _bikeRepository.getUserBikes(_authService.currentUser!.uid);
//       notifyListeners();
//     } catch (e) {
//       print(e.toString());
//     }
//   }

//   // Future<String?> uploadBikePicture(CroppedFile croppedImage) async  {
//   //   try {
//   //     String imageUrl = await _bikeRepository.addImage(_authService.currentUser!.uid, croppedImage);
//   //     return imageUrl;
//   //   } catch (error) {
//   //     rethrow;
//   //   }
//   // }

//   Future<CroppedFile?> loadBikePicture(BuildContext context) async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//     if (image == null) return null;
//     if (!context.mounted) return null;

//     try {
//       final croppedImage = await ImageCropper().cropImage(
//         sourcePath: image.path,
//         aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
//         compressQuality: 50,
//         uiSettings: [
//           AndroidUiSettings(
//             toolbarTitle: "Crop image",
//             toolbarColor: Theme.of(context).colorScheme.surface,
//             toolbarWidgetColor: Theme.of(context).colorScheme.onSurface,
//             activeControlsWidgetColor: Theme.of(context).colorScheme.primary,
//             backgroundColor: Theme.of(context).colorScheme.surface,
//             hideBottomControls: true,
//             aspectRatioPresets: [
//               CropAspectRatioPreset.square,
//             ],
//           ),
//         ],
//       );
//       return croppedImage!;
//     } catch (error) {
//       rethrow;
//     }
//   }

//   Future<void> addBike(String brand, String model, int year, String type,
//       int mileage, CroppedFile croppedImage) async {

//     //     String bikeId = DateTime.now().millisecondsSinceEpoch.toString();

//     // try {
//     //   String imageUrl = await _bikeRepository.addImage(_authService.currentUser!.uid, bikeId ,croppedImage);
//     //   DateTime currentTime = DateTime.now();
//     //   BikeModel newBike = BikeModel(
//     //       id: bikeId,
//     //       userId: _authService.currentUser!.uid,
//     //       brand: brand,
//     //       model: model,
//     //       year: year,
//     //       type: type,
//     //       mileage: mileage,
//     //       imageUrl: imageUrl,
//     //       createdAt: currentTime,
//     //       lastUpdate: currentTime);

//     //   await _bikeRepository.addBike(_authService.currentUser!.uid, newBike);
//     //   _bikes.add(newBike);
//     //   notifyListeners();
//     // } catch (e) {
//     //   print(e.toString());
//     // }
//   }
// }
