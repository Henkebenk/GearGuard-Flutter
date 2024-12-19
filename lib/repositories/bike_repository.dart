import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/component_category_model.dart';
import 'package:gearguard/models/maintenance_model.dart';
import 'package:image_cropper/image_cropper.dart';

/// Repository that handles all Firestore operations related to bikes
class BikeRepository {
  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Map containing recommended service intervals (in kilometers),
  // for different bike components
  final Map<ComponentCategoryModel, int> _recommendedIntervals = {
    ComponentCategoryModel.tires: 5000,
    ComponentCategoryModel.brakePad: 1000,
    ComponentCategoryModel.brakeDisc: 2000,
    ComponentCategoryModel.brakeCable: 1000,
    ComponentCategoryModel.chain: 1250,
    ComponentCategoryModel.cassette: 4000,
    ComponentCategoryModel.chainring: 2000,
    ComponentCategoryModel.derailleur: 2000,
    ComponentCategoryModel.hub: 1750,
    ComponentCategoryModel.rim: 1500,
    ComponentCategoryModel.spokes: 300,
    ComponentCategoryModel.frame: 2000,
    ComponentCategoryModel.fork: 1250,
    ComponentCategoryModel.handlebars: 2000,
    ComponentCategoryModel.saddle: 2000,
    ComponentCategoryModel.pedals: 2000,
    ComponentCategoryModel.lighting: 300,
    ComponentCategoryModel.electricalComponents: 300,
    ComponentCategoryModel.accessories: 2000,
    ComponentCategoryModel.other: 2500,
  };

  // Returns a stream of bikes belonging to a specific user
  Stream<List<BikeModel>> getUserBikeStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('bikes')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BikeModel.fromMap(doc.data())).toList());
  }

  // Retrieves all bikes belonging to a specific user as a one-time fetch
  Future<List<BikeModel>> getUserBikes(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('bikes')
        .get();

    return snapshot.docs.map((doc) => BikeModel.fromMap(doc.data())).toList();
  }

  // Creates a new bike entry in Firestore
  Future<void> createNewBike(
      String bikeId,
      String userId,
      String brand,
      String model,
      int year,
      String type,
      int mileage,
      String imageUrl,
      bool isStravaBike,
      DateTime currentTime) async {
    BikeModel newBike = BikeModel(
      id: bikeId,
      userId: userId,
      brand: brand,
      model: model,
      year: year,
      type: type,
      mileage: mileage,
      imageUrl: imageUrl,
      createdAt: currentTime,
      isStravaBike: isStravaBike,
      lastUpdate: currentTime,
      components: [],
    );

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('bikes')
        .doc(newBike.id)
        .set(newBike.toMap());
  }

  // Retrieves the recommended service interval for a component category
  int getRecommendedServiceInterval(ComponentCategoryModel category) {
    return _recommendedIntervals[category] ?? 5000;
  }

  // Image handling
  Future<String> addImage(String userId, String itemId,
      CroppedFile croppedImage, String folder) async {
    final storageRef =
        _storage.ref().child('user_images').child(userId).child(folder);
    final imageRef = storageRef.child(itemId);
    final imageBytes = await croppedImage.readAsBytes();
    await imageRef.putData(imageBytes);
    var imageUrl = await imageRef.getDownloadURL();
    return imageUrl;
  }

  // Updates an existing bike's information in Firestore
  Future<void> updateBike(String userId, BikeModel bike) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('bikes')
        .doc(bike.id)
        .update(bike.toMap());
  }

  // Deletes an existing bike along with its image
  Future<void> deleteBike(String userId, String bikeId) async {
    final imageRef = _storage.ref().child('user_images/$userId/bikes/$bikeId');
    await imageRef.delete();

    // TODO: Delete all maintenances related to bike!!!
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('bikes')
        .doc(bikeId)
        .delete();
  }

  // Adding maintenance to firestore
  Future<void> addMaintenance(MaintenanceModel maintenance) async {
    await _firestore
        .collection('users')
        .doc(maintenance.userId)
        .collection('maintenances')
        .doc(maintenance.id)
        .set(maintenance.toMap());
  }
}
