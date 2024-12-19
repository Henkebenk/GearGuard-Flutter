import 'package:flutter/material.dart';
import 'package:gearguard/models/forum_category_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Viewmodel for managing the creation of new forum posts
class CreatePostViewmodel extends ChangeNotifier {
  // Services and repositories
  final ForumRepository forumRepository;
  final AuthService authService;

  // State
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String _title = '';
  String _content = '';
  ForumCategoryModel? _category;
  bool _isLoading = false;

  // Getters
  bool get isLoading => _isLoading;
  ForumCategoryModel? get selectedCategory => _category;

  // Constructor
  CreatePostViewmodel({
    required this.forumRepository,
    required this.authService,
  });

  // Setters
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

  // Validation
  String? validateTitle(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.title_empty;
    }
    if (value.length < 3) {
      return AppLocalizations.of(context)!.title_short(3);
    }
    if (value.length > 100) {
      return AppLocalizations.of(context)!.title_long(100);
    }
    return null;
  }

  String? validateContent(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.content_empty;
    }
    if (value.length < 10) {
      return AppLocalizations.of(context)!.content_short(10);
    }
    if (value.length > 1000) {
      return AppLocalizations.of(context)!.content_long(1000);
    }
    return null;
  }

  String? validateCategory(BuildContext context, ForumCategoryModel? value) {
    if (value == null || value == ForumCategoryModel.all) {
      return AppLocalizations.of(context)!.type_empty;
    }
    return null;
  }

  // Creating and publishing post to firebase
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
