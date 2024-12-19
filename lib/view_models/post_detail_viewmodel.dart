import 'package:flutter/material.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/forum_user_detail_model.dart';
import 'package:gearguard/repositories/forum_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Viewmodel for managing the presentation and interaction of a single post
class PostDetailViewmodel extends ChangeNotifier {
  // Services and repositories
  final ForumRepository forumRepository;
  final UserRepository userRepository;
  final AuthService authService;

  // State
  final FocusNode commentFocusNode = FocusNode();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  ForumPostModel? _currentPost;
  List<ForumPostModel> _posts = [];
  final Map<String, ForumUserDetailModel?> _userDetailsCache = {};
  bool _isLoading = false;
  String _newCommentText = '';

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
    notifyListeners();
  }

  // Validation
  String? validateComment(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.comment_empty;
    } else if (value.length < 3) {
      return AppLocalizations.of(context)!.comment_short(3);
    } else if (value.length > 300) {
      return AppLocalizations.of(context)!.comment_short(300);
    }
    return null;
  }

  // Utility methods
  ForumUserDetailModel? getUserDetails(String userId) {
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

  // Adds comment to post on firebase if form validation passes,
  // Hides the keyboard using focus node
  Future<void> addComment() async {
    if (_currentPost == null ||
        authService.currentUser == null ||
        !formKey.currentState!.validate()) return;

    final comment = CommentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: authService.currentUser!.uid,
      content: _newCommentText.trim(),
      createdAt: DateTime.now(),
    );

    await forumRepository.addComment(_currentPost!.id, comment);
    _newCommentText = '';
    formKey.currentState!.reset();
    commentFocusNode.unfocus();
    notifyListeners();
  }
}
