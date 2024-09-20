import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import '../features/bike_management/models/bike_model.dart';
import 'package:image_picker/image_picker.dart';


class FirebaseService extends ChangeNotifier{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // --- [ Auth ] ---
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- [ Bike ] ---
  Future<List<BikeModel>> getBikesForUser(String userId) async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('bikes')
          .get();
      
      return querySnapshot.docs
          .map((doc) => BikeModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting bikes: $e');
      return [];
    }
  }

  Future<void> addBike(String userId, BikeModel bike) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('bikes')
          .add(bike.toMap());
    } catch (e) {
      print('Error adding bike: $e');
    }
  }

    // Image upload method
  Future<String?> uploadImage(XFile image) async {
    try {
      final userId = _auth.currentUser!.uid;
      final storageRef = _storage.ref().child('user_images').child(userId);
      final imageRef = storageRef.child(userId);
      final imageBytes = await image.readAsBytes();
      await imageRef.putData(imageBytes);
      return await imageRef.getDownloadURL();     
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
}