import 'package:flutter/material.dart';
import 'package:gearguard/models/guide_category_model.dart';
import 'package:gearguard/models/guide_model.dart';
import 'package:gearguard/repositories/guide_repository.dart';

class GuidesViewmodel extends ChangeNotifier {
  final GuideRepository guideRepository;
  GuideCategoryModel? _category = GuideCategoryModel.all;

  List<GuideModel> _guides = [];
  bool _isLoading = false;

  List<GuideModel> get guides => _guides;
  bool get isLoading => _isLoading;
  GuideCategoryModel? get currentCategory => _category;

  GuidesViewmodel({required this.guideRepository}) {
    fetchGuides();
  }

  Future<void> fetchGuides() async {
    _isLoading = true;
    notifyListeners();

    if (_category == GuideCategoryModel.all) {
      guideRepository.getGuides().listen((guides) {
        _guides = guides;
        _isLoading = false;
        notifyListeners();
      });
    } else {
      guideRepository.getGuidesByCategory(_category!.name).listen((guides) {
        _guides = guides;
        _isLoading = false;
        notifyListeners();
      });
    }
  }

  void setCategory(GuideCategoryModel value) {
    _category = value;
    fetchGuides();
  }
}
