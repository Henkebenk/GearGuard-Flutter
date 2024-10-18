import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<ForumUserDetail> getForumUserDetails(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .get();
  
    return ForumUserDetail.fromMap(snapshot.data()!);
  }

  Future<void> updatePublicDisplayname(String userId, String displayName) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .set({'displayName': displayName}, SetOptions(merge: true));
  }

  Future<void> updatePublicImageUrl(String userId, String imageUrl) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .set({'imageUrl': imageUrl}, SetOptions(merge: true));
  }
}
