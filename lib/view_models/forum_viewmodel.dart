import 'package:flutter/material.dart';
import 'package:gearguard/models/forum_category_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/auth_service.dart';

class ForumViewmodel extends ChangeNotifier {
  final ForumRepository forumRepository;
  final UserRepository userRepository;
  final AuthService authService;
  ForumCategoryModel? _category = ForumCategoryModel.all;

  List<ForumPostModel> _posts = [];
  bool _isLoading = false;

  List<ForumPostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  ForumCategoryModel? get currentCategory => _category;

  ForumViewmodel(
      {required this.forumRepository,
      required this.userRepository,
      required this.authService}) {
    fetchPosts();
  }

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();

    if (_category == ForumCategoryModel.all) {
      print("Fetching without category");
      forumRepository.getPosts().listen((posts) {
        _posts = posts;
        _isLoading = false;
        notifyListeners();
      });
    } else {
      forumRepository.getPostsByCategory(_category!.name).listen((posts) {
        _posts = posts;
        _isLoading = false;
        notifyListeners();
      });
    }
  }

  Future<ForumUserDetail?> getForumUserDetails(String userId) {
    return userRepository.getForumUserDetails(userId);
  }

  Future<void> addPost(String userId, String title, String content,
      ForumCategoryModel category) async {
    final post = ForumPostModel(
      id: '',
      userId: userId,
      title: title,
      content: content,
      category: category,
      createdAt: DateTime.now(),
    );
    await forumRepository.addPost(post);
  }

  void setCategory(ForumCategoryModel value) {
    _category = value;
    fetchPosts();
  }

  bool isLikedByCurrentUser(String postId) {
    final user = authService.currentUser;
    if (user == null) return false;

    final post = posts.firstWhere((post) => post.id == postId);
    return post.likedBy.contains(user.uid);
  }

  Future<void> toggleLike(String postId) async {
    if (authService.currentUser == null) {
      return;
    }
    try {
      await forumRepository.toggleLike(postId, authService.currentUser!.uid);
    } catch (e) {
      print('Error toggling like: $e');
      rethrow;
    }
  }
}
