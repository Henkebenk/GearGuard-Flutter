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

  bool get isStravaTokenExpired {
    if (stravaTokenExpiration == null) return true;
    return DateTime.now()
        .isAfter(stravaTokenExpiration!.subtract(Duration(minutes: 5)));
  }

  bool get isStravaConnected {
    return stravaAccessToken != null && stravaAthleteId != null;
  }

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
}
