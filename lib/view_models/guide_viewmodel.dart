import 'package:flutter/material.dart';
import 'package:gearguard/models/guide_model.dart';
import 'package:gearguard/repositories/guide_repository.dart';

/// Viewmodel for managing the presentation of a single guide
class GuideViewmodel extends ChangeNotifier {
  // Services and repositories
  final GuideRepository _guideRepository;

  // State
  GuideModel? _currentGuide;
  bool _isLoading = false;
  List<GuideModel> _guides = [];

  // Getters
  bool get isLoading => _isLoading;
  GuideModel? get guide => _currentGuide;

  // Constructor
  GuideViewmodel({
    required GuideRepository guideRepository,
  }) : _guideRepository = guideRepository {
    subscribeToGuides();
  }

  // Listeners and Initialization
  Future<void> subscribeToGuides() async {
    if (_guides.isEmpty) {
      _guideRepository.getGuides().listen((guides) {
        _guides = guides;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // Utility methods
  GuideModel? getCurrentGuide(String guideId) {
    _currentGuide = _guides.where((guide) => guide.id == guideId).firstOrNull;
    return _currentGuide;
  }

  void clearCurrentGuide() {
    _currentGuide = null;
    notifyListeners();
  }
}
