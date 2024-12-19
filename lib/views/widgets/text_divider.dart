import 'package:flutter/material.dart';

/// A widget for separating sections by a divider with text
class TextDivider extends StatelessWidget {
  final bool leftDiv;
  final bool rightDiv;
  final String text;

  const TextDivider({
    super.key,
    this.leftDiv = true,
    this.rightDiv = true,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (leftDiv) Expanded(child: Divider()),
        Padding(
          padding:
              EdgeInsets.only(left: (leftDiv == true) ? 16 : 0, right: 16.0),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (rightDiv) Expanded(child: Divider()),
      ],
    );
  }
}
