import 'package:flutter/material.dart';

/// A widget to display a styled alert popup
class CustomAlertDialog extends StatelessWidget {
  final String alertTitle;
  final String alertDescription;
  final List<Widget> actions;

  const CustomAlertDialog({
    required this.alertTitle,
    required this.alertDescription,
    required this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(alertTitle),
      content: Text(alertDescription),
      actions: actions,
    );
  }
}
