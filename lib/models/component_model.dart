import 'package:gearguard/models/component_category_model.dart';

/// Model representing a bike component
class ComponentModel {
  final String id;
  final String bikeId;
  final String userId;
  final String brand;
  final String model;
  final ComponentCategoryModel category;
  final int mileage;
  int lastService;
  final int serviceInterval;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime lastUpdate;

  // Constructor
  ComponentModel(
      {required this.id,
      required this.bikeId,
      required this.userId,
      required this.brand,
      required this.model,
      required this.category,
      required this.mileage,
      required this.lastService,
      required this.serviceInterval,
      this.imageUrl,
      required this.createdAt,
      required this.lastUpdate});

  // Converts component model to a map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'componentId': id,
      'bikeId': bikeId,
      'userId': userId,
      'brand': brand,
      'model': model,
      'category': category.name,
      'mileage': mileage,
      'lastService': lastService,
      'serviceInterval': serviceInterval,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'lastUpdate': lastUpdate
    };
  }

  // Creates a component model from Firestore data
  factory ComponentModel.fromMap(Map<String, dynamic> map) {
    return ComponentModel(
      id: map['componentId'] ?? 0,
      bikeId: map['bikeId'] ?? 0,
      userId: map['userId'] ?? 'Unknown',
      brand: map['brand'] ?? 'Unknown',
      model: map['model'] ?? 'Unknown',
      category: CategoryEnumExtension.fromString(map['category'] ?? ''),
      mileage: map['mileage'] ?? 0,
      lastService: map['lastService'] ?? 0,
      serviceInterval: map['serviceInterval'] ?? 0,
      imageUrl: map['imageUrl'],
      createdAt: map['createdAt'].toDate(),
      lastUpdate: map['lastUpdate'].toDate(),
    );
  }
}
