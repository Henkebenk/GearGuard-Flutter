import 'package:cloud_firestore/cloud_firestore.dart';

class MyUser {
  final String email;
  final String displayName;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime lastLogin;

  MyUser({
    required this.email,
    required this.displayName,
    this.imageUrl,
    required this.createdAt,
    required this.lastLogin
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'lastLogin' : lastLogin
    };
  }

  factory MyUser.fromMap(Map<String, dynamic> map) {
    return MyUser(
      email: map['email'] ?? 'Unknown',
      displayName: map['displayName'] ?? 'Unknown',
      imageUrl: map['imageUrl'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      lastLogin: (map['lastLogin'] as Timestamp).toDate(),
    );
  }
}

