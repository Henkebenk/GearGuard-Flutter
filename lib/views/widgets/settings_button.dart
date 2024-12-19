import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A widget for displaying a settings item
class SettingsButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData? iconData;
  final String? svgIconUrl;
  final String label;
  const SettingsButton(
      {required this.onPressed,
      this.iconData,
      required this.label,
      this.svgIconUrl});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              (iconData != null)
                  ? Icon(
                      iconData,
                      color: Theme.of(context).colorScheme.secondary,
                    )
                  : SvgPicture.asset(
                      svgIconUrl ?? "",
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.secondary,
                        BlendMode.srcIn,
                      ),
                    ),
              SizedBox(
                width: 8,
              ),
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
