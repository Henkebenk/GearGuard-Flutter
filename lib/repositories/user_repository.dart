import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<UserModel?> getUser(String userId) async {
    try {
      final snapshot = await _firestore.collection('users').doc(userId).get();

      if (!snapshot.exists || snapshot.data() == null) {
        // Return null if document doesn't exist
        return null;
      }

      // Add the uid to the data map before creating UserModel
      final data = snapshot.data()!;
      data['uid'] = userId; // Ensure uid is present
      return UserModel.fromMap(data);
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<ForumUserDetail> getForumUserDetails(String userId) async {
    final snapshot = await _firestore.collection('users').doc(userId).get();
    return ForumUserDetail.fromMap(snapshot.data()!);
  }

  Future<void> updatePublicDisplayname(
      String userId, String displayName) async {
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

//   _____   _______   _____             __      __
//  / ____| |__   __| |  __ \      /\    \ \    / /    /\
// | (___      | |    | |__) |    /  \    \ \  / /    /  \
//  \___ \     | |    |  _  /    / /\ \    \ \/ /    / /\ \
//  ____) |    | |    | | \ \   / ____ \    \  /    / ____ \
// |_____/     |_|    |_|  \_\ /_/    \_\    \/    /_/    \_\

  Future<void> updateStravaData(
    String userId, {
    String? accessToken,
    String? refreshToken,
    DateTime? tokenExpiration,
    String? athleteId,
  }) async {
    final updates = <String, dynamic>{};

    if (accessToken != null) updates['stravaAccessToken'] = accessToken;
    if (refreshToken != null) updates['stravaRefreshToken'] = refreshToken;
    if (tokenExpiration != null) {
      updates['stravaTokenExpiration'] = tokenExpiration.toIso8601String();
    }
    if (athleteId != null) updates['stravaAthleteId'] = athleteId;

    await _firestore
        .collection('users')
        .doc(userId)
        .set(updates, SetOptions(merge: true));
  }

  Future<void> clearStravaData(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'stravaAccessToken': FieldValue.delete(),
      'stravaRefreshToken': FieldValue.delete(),
      'stravaTokenExpiration': FieldValue.delete(),
      'stravaAthleteId': FieldValue.delete(),
    });
  }
}
