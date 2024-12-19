import 'package:flutter/material.dart';

/// A widget to display a difficulty level based on a int value 0-5
class DifficultyIndicator extends StatelessWidget {
  const DifficultyIndicator({
    super.key,
    required this.context,
    required this.difficulty,
  });

  final BuildContext context;
  final int difficulty;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          Icons.circle,
          size: 10,
          color: index < difficulty
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
        );
      }),
    );
  }
}
