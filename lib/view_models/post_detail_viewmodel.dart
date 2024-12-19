import 'package:flutter/material.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/auth_service.dart';

/// Viewmodel for managing the presentation and interaction of a single post
class PostDetailViewmodel extends ChangeNotifier {
  // Services and repositories
  final ForumRepository forumRepository;
  final UserRepository userRepository;
  final AuthService authService;

  // State
  ForumPostModel? _currentPost;
  List<ForumPostModel> _posts = [];
  final Map<String, ForumUserDetail?> _userDetailsCache = {};
  bool _isLoading = false;
  String _newCommentText = '';

  // Controllers
  final TextEditingController commentController = TextEditingController();

  // Getters
  ForumPostModel? get post => _currentPost;
  bool get isLoading => _isLoading;
  String get newCommentText => _newCommentText;

  // Constructor
  PostDetailViewmodel({
    required this.forumRepository,
    required this.userRepository,
    required this.authService,
  }) {
    subscribeToPosts();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  // Listeners and Initialization
  Future<void> subscribeToPosts() async {
    if (_posts.isEmpty) {
      forumRepository.getPosts().listen((posts) {
        _posts = posts;
        notifyListeners();
      });
    }
  }

  // Setters
  void setNewCommentText(String value) {
    _newCommentText = value;
  }

  // Utility methods
  ForumUserDetail? getUserDetails(String userId) {
    if (!_userDetailsCache.keys.contains(userId)) {
      _fetchUserDetailsForComments();
    }
    return _userDetailsCache[userId];
  }

  Future<void> _fetchUserDetailsForComments() async {
    if (_currentPost == null) return;

    final commenterIds =
        _currentPost!.comments.map((comment) => comment.userId).toSet();
    for (final userId in commenterIds) {
      await _fetchAndCacheUserDetails(userId);
    }
  }

  Future<void> _fetchAndCacheUserDetails(String userId) async {
    if (!_userDetailsCache.containsKey(userId)) {
      final userDetails = await userRepository.getForumUserDetails(userId);
      _userDetailsCache[userId] = userDetails;
      notifyListeners();
    }
  }

  ForumPostModel? getCurrentPost(String postId) {
    _currentPost = _posts.where((post) => post.id == postId).firstOrNull;
    _fetchAndCacheUserDetails(_currentPost!.userId);
    // Sort comments by latest published
    _currentPost!.comments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return _currentPost;
  }

  bool isLikedByCurrentUser() {
    if (_currentPost == null || authService.currentUser == null) return false;
    return _currentPost!.likedBy.contains(authService.currentUser!.uid);
  }

  int getLikeCount() {
    return _currentPost?.likedBy.length ?? 0;
  }

  Future<void> toggleLike() async {
    if (_currentPost == null || authService.currentUser == null) return;
    await forumRepository.toggleLike(
        _currentPost!.id, authService.currentUser!.uid);
  }

  // Adds comment to post on firebase
  Future<void> addComment() async {
    if (_currentPost == null ||
        authService.currentUser == null ||
        _newCommentText.trim().isEmpty) return;

    final comment = CommentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: authService.currentUser!.uid,
      content: _newCommentText.trim(),
      createdAt: DateTime.now(),
    );

    await forumRepository.addComment(_currentPost!.id, comment);
    _newCommentText = '';
    commentController.clear();
    notifyListeners();
  }
}
