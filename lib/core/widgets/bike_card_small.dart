import 'package:flutter/material.dart';
import 'package:gearguard/features/bike_management/models/bike_model.dart';

class BikeCardSmall extends StatelessWidget {
  const BikeCardSmall({
    super.key,
    required this.bike,
  });

  final BikeModel bike;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [Text(bike.brand), Text(bike.model)],
        ),
      ),
    );
  }
}
