import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gearguard/models/forum_user_detail_model.dart';
import 'package:gearguard/models/user_model.dart';

/// Repository that handles all Firestore operations related to user data
class UserRepository {
  // Firebase instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Retrieves user data by ID, returns null if suer is not found
  Future<UserModel?> getUser(String userId) async {
    final snapshot = await _firestore.collection('users').doc(userId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    final data = snapshot.data()!;
    data['uid'] = userId;
    return UserModel.fromMap(data);
  }

  // Retrieves forum-specific user details (public user information)
  Future<ForumUserDetailModel> getForumUserDetails(String userId) async {
    final snapshot = await _firestore.collection('users').doc(userId).get();
    return ForumUserDetailModel.fromMap(snapshot.data()!);
  }

  // Updates user's public display name
  Future<void> updatePublicDisplayname(
      String userId, String displayName) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .set({'displayName': displayName}, SetOptions(merge: true));
  }

  // Updates user's public profile image URL
  Future<void> updatePublicImageUrl(String userId, String imageUrl) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .set({'imageUrl': imageUrl}, SetOptions(merge: true));
  }

  // Updates Strava-related user data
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

  // Removes all Strava-related data from user document
  Future<void> clearStravaData(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'stravaAccessToken': FieldValue.delete(),
      'stravaRefreshToken': FieldValue.delete(),
      'stravaTokenExpiration': FieldValue.delete(),
      'stravaAthleteId': FieldValue.delete(),
    });
  }
}
