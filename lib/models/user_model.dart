import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String uid;
  final String? displayName;
  final String? email;
  final String? photoURL;
  // Strava integration
  String? stravaAccessToken;
  String? stravaRefreshToken;
  DateTime? stravaTokenExpiration;
  String? stravaAthleteId;

  UserModel({
    required this.uid,
    this.displayName,
    this.email,
    this.photoURL,
    this.stravaAccessToken,
    this.stravaRefreshToken,
    this.stravaTokenExpiration,
    this.stravaAthleteId,
  });

  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoURL: user.photoURL,
    );
  }
}
