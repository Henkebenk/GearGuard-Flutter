import 'package:cloud_firestore/cloud_firestore.dart';

class Bike {
  final String userId;
  final String brand;
  final String model;
  final int year;
  final String type;
  final int mileage;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime lastUpdate;

  Bike({
    required this.userId,
    required this.brand,
    required this.model,
    required this.year,
    required this.type,
    required this.mileage,
    this.imageUrl,
    required this.createdAt,
    required this.lastUpdate
  });

  Map<String, dynamic> toMap() {
    return {
      'userId' : userId,
      'brand': brand,
      'model': model,
      'year' : year,
      'type' : type,
      'mileage': mileage,
      'imageUrl': imageUrl,
      'createdAt' : createdAt,
      'lastUpdate' : lastUpdate
    };
  }

  factory Bike.fromMap(Map<String, dynamic> map) {
    print("In bike.fromMap -> ${map['createdAt']}");  
    return Bike(
      userId: map['userId'] ?? 'Unknown',
      brand: map['brand'] ?? 'Unknown',
      model: map['model'] ?? 'Unknown',
      year: map['year'] ?? 0,
      type: map['type'] ?? 'Unknown',
      mileage: map['mileage'] ?? 0,
      imageUrl: map['imageUrl'],
      createdAt : map['createdAt'].toDate(),
      lastUpdate: map['lastUpdate'].toDate(),
    );
  }
}