import 'package:flutter/material.dart';
import 'package:gearguard/models/forum_category_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/services/auth_service.dart';

class CreatePostViewmodel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final ForumRepository forumRepository;
  final AuthService authService;

  String _title = '';
  String _content = '';
  ForumCategoryModel? _category;
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  ForumCategoryModel? get selectedCategory => _category;

  CreatePostViewmodel({
    required this.forumRepository,
    required this.authService,
  });

  void setTitle(String value) {
    _title = value;
    notifyListeners();
  }

  void setContent(String value) {
    _content = value;
    notifyListeners();
  }

  void setCategory(ForumCategoryModel value) {
    _category = value;
    notifyListeners();
  }

  String? validateTitle(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return 'Title cannot be empty';
    }
    if (value.length < 3) {
      return 'Title must be at least 3 characters long';
    }
    if (value.length > 100) {
      return 'Title must be less than 100 characters';
    }
    return null;
  }

  String? validateContent(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return 'Content cannot be empty';
    }
    if (value.length < 10) {
      return 'Content must be at least 10 characters long';
    }
    if (value.length > 1000) {
      return 'Content must be less than 1000 characters';
    }
    return null;
  }

  String? validateCategory(BuildContext context, ForumCategoryModel? value) {
    if (value == null || value == ForumCategoryModel.all) {
      return 'Please select a category';
    }
    return null;
  }

  Future<void> createPost() async {
    if (_category == null) return;

    final user = authService.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final post = ForumPostModel(
        id: '',
        userId: user.uid,
        title: _title,
        content: _content,
        category: _category!,
        createdAt: DateTime.now(),
        likedBy: [],
        comments: [],
      );

      await forumRepository.addPost(post);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
