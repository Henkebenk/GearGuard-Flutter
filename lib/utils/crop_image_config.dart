import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

/// Configuration for Image Cropper widget
class CropImageConfig {
  final String toolbarTitle;
  final Color toolbarColor;
  final Color toolbarWidgetColor;
  final Color activeControlsWidgetColor;
  final Color backgroundColor;

  // Constructor
  const CropImageConfig({
    required this.toolbarTitle,
    required this.toolbarColor,
    required this.toolbarWidgetColor,
    required this.activeControlsWidgetColor,
    required this.backgroundColor,
  });

  AndroidUiSettings toAndroidSettings() => AndroidUiSettings(
        toolbarTitle: toolbarTitle,
        toolbarColor: toolbarColor,
        toolbarWidgetColor: toolbarWidgetColor,
        activeControlsWidgetColor: activeControlsWidgetColor,
        backgroundColor: backgroundColor,
        hideBottomControls: true,
        aspectRatioPresets: [CropAspectRatioPreset.square],
      );
}
