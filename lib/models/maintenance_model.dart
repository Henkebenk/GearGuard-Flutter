import 'package:gearguard/models/component_model.dart';

/// Model representing a maintenane task
class MaintenanceModel {
  final String id;
  final String bikeId;
  final String userId;
  final DateTime date;
  List<ComponentModel> components = [];
  int atMileage;
  String? notes;

  // Constructor
  MaintenanceModel({
    required this.id,
    required this.bikeId,
    required this.userId,
    required this.date,
    required this.components,
    required this.atMileage,
    this.notes,
  });

  // Converts maintenance model to a map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'maintenanceId': id,
      'bikeId': bikeId,
      'userId': userId,
      'date': date,
      'atMileage': atMileage,
      'notes': notes,
      'components': components.map((component) => component.toMap()).toList(),
    };
  }

  // Creates a maintenance model from Firestore data
  factory MaintenanceModel.fromMap(Map<String, dynamic> map) {
    return MaintenanceModel(
      id: map['maintenanceId'] ?? 0,
      bikeId: map['bikeId'] ?? 0,
      userId: map['userId'] ?? 'Unknown',
      date: map['date'].toDate(),
      atMileage: map['atMileage'] ?? 0,
      notes: map['notes'],
      components: (map['components'] as List<dynamic>?)
              ?.map((componentMap) => ComponentModel.fromMap(componentMap))
              .toList() ??
          [],
    );
  }
}
