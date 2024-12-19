import 'package:firebase_auth/firebase_auth.dart';

/// Model representing a user
class UserModel {
  final String uid;
  final String? displayName;
  final String? email;
  final String? photoURL;
  String? stravaAccessToken;
  String? stravaRefreshToken;
  DateTime? stravaTokenExpiration;
  String? stravaAthleteId;

  // Constructor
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

  // Creates a user model from Firebase Auth user
  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoURL: user.photoURL,
    );
  }

  // Converts user model to a map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoURL': photoURL,
      'stravaAccessToken': stravaAccessToken,
      'stravaRefreshToken': stravaRefreshToken,
      'stravaTokenExpiration': stravaTokenExpiration?.toIso8601String(),
      'stravaAthleteId': stravaAthleteId,
    };
  }

  // Creates a user model from Firestore data
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      displayName: map['displayName'],
      email: map['email'],
      photoURL: map['photoURL'],
      stravaAccessToken: map['stravaAccessToken'],
      stravaRefreshToken: map['stravaRefreshToken'],
      stravaTokenExpiration: map['stravaTokenExpiration'] != null
          ? DateTime.parse(map['stravaTokenExpiration'])
          : null,
      stravaAthleteId: map['stravaAthleteId'],
    );
  }

  // Creates a copy of the user model with updated Strava data
  UserModel copyWith({
    String? stravaAccessToken,
    String? stravaRefreshToken,
    DateTime? stravaTokenExpiration,
    String? stravaAthleteId,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName,
      email: email,
      photoURL: photoURL,
      stravaAccessToken: stravaAccessToken ?? this.stravaAccessToken,
      stravaRefreshToken: stravaRefreshToken ?? this.stravaRefreshToken,
      stravaTokenExpiration:
          stravaTokenExpiration ?? this.stravaTokenExpiration,
      stravaAthleteId: stravaAthleteId ?? this.stravaAthleteId,
    );
  }

  // Checks if user has active Strava connection
  bool get isStravaConnected {
    return stravaAccessToken != null && stravaAthleteId != null;
  }
}
