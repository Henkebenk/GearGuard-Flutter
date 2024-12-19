import 'package:flutter/material.dart';

/// A widget for displaying detailed information
class DetailTile extends StatelessWidget {
  final String type;
  final String detail;

  const DetailTile({super.key, required this.type, required this.detail});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            type,
            style: TextStyle(fontWeight: FontWeight.w600, height: 1.2),
          ),
          Text(
            detail,
            style: TextStyle(
                color: Theme.of(context).colorScheme.secondary, height: 1.2),
          ),
        ],
      ),
    );
  }
}
