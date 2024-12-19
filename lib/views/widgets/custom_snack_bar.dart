import 'package:flutter/material.dart';

/// A widget for displaying a custom styled snackbar message
class CustomSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    IconData icon = Icons.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final snackBar = SnackBar(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      content: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      duration: duration,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
