import 'package:gearguard/models/component_model.dart';

/// Model representing a bike
class BikeModel {
  final String id;
  final String userId;
  final String brand;
  final String model;
  final int year;
  final String type;
  final int mileage;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime lastUpdate;
  List<ComponentModel> components;
  final bool isStravaBike;

  // Constructor
  BikeModel({
    required this.id,
    required this.userId,
    required this.brand,
    required this.model,
    required this.year,
    required this.type,
    required this.mileage,
    this.imageUrl,
    required this.createdAt,
    required this.lastUpdate,
    required this.components,
    required this.isStravaBike,
  });

  // Converts bike model to a map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'brand': brand,
      'model': model,
      'year': year,
      'type': type,
      'mileage': mileage,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'lastUpdate': lastUpdate,
      'isStravaBike': isStravaBike,
      'components': components.map((component) => component.toMap()).toList(),
    };
  }

  // Creates a bike model from Firestore data
  factory BikeModel.fromMap(Map<String, dynamic> map) {
    return BikeModel(
      id: map['id'] ?? 'Unknown',
      userId: map['userId'] ?? 'Unknown',
      brand: map['brand'] ?? 'Unknown',
      model: map['model'] ?? 'Unknown',
      year: map['year'] ?? 0,
      type: map['type'] ?? 'Unknown',
      mileage: map['mileage'] ?? 0,
      imageUrl: map['imageUrl'],
      createdAt: map['createdAt'].toDate(),
      lastUpdate: map['lastUpdate'].toDate(),
      isStravaBike: map['isStravaBike'] ?? false,
      components: (map['components'] as List<dynamic>?)
              ?.map((componentMap) => ComponentModel.fromMap(componentMap))
              .toList() ??
          [],
    );
  }
}
