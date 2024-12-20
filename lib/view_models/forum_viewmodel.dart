import 'package:flutter/material.dart';
import 'package:gearguard/models/forum_category_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail_model.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/auth_service.dart';

/// Viewmodel for displaying and interacting with forum posts
class ForumViewmodel extends ChangeNotifier {
  // Services and repositories
  final ForumRepository forumRepository;
  final UserRepository userRepository;
  final AuthService authService;

  // State
  ForumCategoryModel? _category = ForumCategoryModel.all;
  List<ForumPostModel> _posts = [];
  bool _isLoading = false;
  String _searchTerm = '';

  // Cache for user details to avoid multiple API calls
  final Map<String, ForumUserDetailModel?> _userDetailsCache = {};

  // Getters
  List<ForumPostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  ForumCategoryModel? get currentCategory => _category;
  String get searchTerm => _searchTerm;

  // Constructor
  ForumViewmodel({
    required this.forumRepository,
    required this.userRepository,
    required this.authService,
  }) {
    fetchPosts();
  }

  // Setters
  void setCategory(ForumCategoryModel value) {
    _category = value;
    fetchPosts();
  }

  void setSearchTerm(String value) {
    _searchTerm = value;
    fetchPosts();
  }

  // Utility methods
  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();

    if (_category == ForumCategoryModel.all) {
      if (_searchTerm.isEmpty) {
        forumRepository.getPosts().listen((posts) async {
          _posts = posts;
          _isLoading = false;
          await _fetchUserDetailsForPosts(posts);
          notifyListeners();
        });
      } else {
        forumRepository.searchPosts(_searchTerm).listen((posts) async {
          _posts = posts;
          _isLoading = false;
          await _fetchUserDetailsForPosts(posts);
          notifyListeners();
        });
      }
    } else {
      if (_searchTerm.isEmpty) {
        forumRepository
            .getPostsByCategory(_category!.name)
            .listen((posts) async {
          _posts = posts;
          _isLoading = false;
          await _fetchUserDetailsForPosts(posts);
          notifyListeners();
        });
      } else {
        forumRepository.searchPosts(_searchTerm).listen((posts) async {
          // Filter category locally
          _posts = posts.where((post) => post.category == _category).toList();
          _isLoading = false;
          await _fetchUserDetailsForPosts(posts);
          notifyListeners();
        });
      }
    }
  }

  /// Fetch user details and store them in the cache
  Future<void> _fetchUserDetailsForPosts(List<ForumPostModel> posts) async {
    final userIds = posts.map((post) => post.userId).toSet();
    for (final userId in userIds) {
      if (!_userDetailsCache.containsKey(userId)) {
        try {
          final userDetails = await userRepository.getForumUserDetails(userId);
          _userDetailsCache[userId] = userDetails;
        } catch (e) {
          _userDetailsCache[userId] = null;
        }
      }
    }
  }

  /// Get cached user details
  ForumUserDetailModel? getUserDetails(String userId) {
    return _userDetailsCache[userId];
  }

  // Like-related operations
  bool isLikedByCurrentUser(String postId) {
    final user = authService.currentUser;
    if (user == null) return false;

    final post = posts.firstWhere((post) => post.id == postId);
    return post.likedBy.contains(user.uid);
  }

  Future<void> toggleLike(String postId) async {
    if (authService.currentUser == null) return;
    await forumRepository.toggleLike(postId, authService.currentUser!.uid);
  }
}
