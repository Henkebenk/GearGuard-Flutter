
import 'package:flutter/material.dart';
import 'package:gearguard/models/component_model.dart';

class MaintenanceModel {
  final String id;
  final String bikeId;
  final String userId;
  final DateTime date;
  List<ComponentModel> components = [];
  int atMileage;
  String? notes;

  MaintenanceModel({
    required this.id,
    required this.bikeId,
    required this.userId,
    required this.date,
    required this.components,
    required this.atMileage,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'maintenanceId' : id,
      'bikeId' : bikeId,
      'userId' : userId,
      'date' : date,
      'atMileage': atMileage,
      'notes': notes,
      'components': components.map((component) => component.toMap()).toList(),
    };
  }

  factory MaintenanceModel.fromMap(Map<String, dynamic> map) {
    print("In bike.fromMap -> ${map['createdAt']}");  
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