import 'package:flutter/material.dart';
import 'package:gearguard/models/guide_model.dart';
import 'package:gearguard/repositories/guide_repository.dart';

class GuideViewmodel extends ChangeNotifier {
  final GuideRepository _guideRepository;
  GuideModel? _currentGuide;
  bool _isLoading = false;
  List<GuideModel> _guides = [];

  GuideViewmodel({
    required GuideRepository guideRepository,
  }) : _guideRepository = guideRepository {
    subscribeToGuides();
  }

  bool get isLoading => _isLoading;
  GuideModel? get guide => _currentGuide;

  Future<void> subscribeToGuides() async {
    if (_guides.isEmpty) {
      _guideRepository.getGuides().listen((guides) {
        _guides = guides;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  GuideModel? getCurrentGuide(String guideId) {
    _currentGuide = _guides.where((guide) => guide.id == guideId).firstOrNull;
    return _currentGuide;
  }

  void clearCurrentGuide() {
    _currentGuide = null;
    notifyListeners();
  }
}
