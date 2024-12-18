import 'package:flutter/material.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/auth_service.dart';

class PostDetailViewmodel extends ChangeNotifier {
  final ForumRepository forumRepository;
  final UserRepository userRepository;
  final AuthService authService;

  ForumPostModel? _currentPost;
  List<ForumPostModel> _posts = [];
  ForumUserDetail? _postAuthor;
  bool _isLoading = false;
  String _newCommentText = '';
  final TextEditingController commentController = TextEditingController();

  ForumPostModel? get post => _currentPost;
  ForumUserDetail? get postAuthor => _postAuthor;
  bool get isLoading => _isLoading;
  String get newCommentText => _newCommentText;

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

  void subscribeToPosts() {
    forumRepository.getPosts().listen((posts) {
      if (_currentPost != null) {
        _currentPost = posts.where((p) => p.id == _currentPost!.id).firstOrNull;
        notifyListeners();
      }
      _posts = posts;
    });
  }

  Future<ForumPostModel?> getCurrentPost(String postId) async {
    _currentPost = _posts.where((post) => post.id == postId).firstOrNull;

    if (_currentPost != null) {
      if (_currentPost!.comments.isNotEmpty) {
        _currentPost!.comments
            .sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }

      _postAuthor =
          await userRepository.getForumUserDetails(_currentPost!.userId);
    }

    return _currentPost;
  }

  void setNewCommentText(String value) {
    _newCommentText = value;
  }

  void clearCurrentPost() {
    _currentPost = null;
    _postAuthor = null;
    notifyListeners();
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

    try {
      await forumRepository.toggleLike(
          _currentPost!.id, authService.currentUser!.uid);
    } catch (e) {
      print('Error toggling like: $e');
      rethrow;
    }
  }

  Future<void> addComment() async {
    if (_currentPost == null ||
        authService.currentUser == null ||
        _newCommentText.trim().isEmpty) return;

    try {
      final comment = CommentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: authService.currentUser!.uid,
        content: _newCommentText.trim(),
        createdAt: DateTime.now(),
      );

      await forumRepository.addComment(_currentPost!.id, comment);
      _newCommentText = '';
      notifyListeners();
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

  Future<ForumUserDetail?> getCommentAuthorDetails(String userId) {
    return userRepository.getForumUserDetails(userId);
  }
}
