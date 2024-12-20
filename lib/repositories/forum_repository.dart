import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';

/// Repository that handles all Firestore operations related to forum posts
class ForumRepository {
  // Firebase instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Adds a new forum post to Firestore
  Future<void> addPost(ForumPostModel post) async {
    await _firestore.collection('forumPosts').add(post.toMap());
  }

  // Returns a stream of all forum posts, sorted by creation date
  Stream<List<ForumPostModel>> getPosts() {
    return _firestore
        .collection('forumPosts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              return ForumPostModel.fromMap(doc.data(), doc.id);
            }).toList());
  }

  // Returns a stream of forum posts filtered by category
  Stream<List<ForumPostModel>> getPostsByCategory(String category) {
    return _firestore
        .collection('forumPosts')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ForumPostModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Returns a stream of forum posts filtered by keyword
  Stream<List<ForumPostModel>> searchPosts(String searchTerm) {
    if (searchTerm.isEmpty) {
      return getPosts();
    }

    searchTerm = searchTerm.toLowerCase();

    return _firestore
        .collection('forumPosts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ForumPostModel.fromMap(doc.data(), doc.id))
            .where((post) =>
                post.title.toLowerCase().contains(searchTerm) ||
                post.content.toLowerCase().contains(searchTerm))
            .toList());
  }

  // Returns a stream of a specific forum post by its ID
  Stream<ForumPostModel> getPostById(String postId) {
    return _firestore
        .collection('forumPosts')
        .doc(postId)
        .snapshots()
        .map((doc) => ForumPostModel.fromMap(doc.data()!, doc.id));
  }

  // Adds a comment to a specific forum post using a transaction
  Future<void> addComment(String postId, CommentModel comment) async {
    final postRef = _firestore.collection('forumPosts').doc(postId);
    return _firestore.runTransaction((transaction) async {
      final postDoc = await transaction.get(postRef);
      if (!postDoc.exists) {
        throw Exception('Post not found');
      }

      // Get current comments and add new one
      List<Map<String, dynamic>> comments =
          List<Map<String, dynamic>>.from(postDoc.data()?['comments'] ?? []);
      comments.add(comment.toMap());

      // Update post ref with new comments object using transaction
      transaction.update(postRef, {'comments': comments});
    });
  }

  // Toggles like status for a user on a specific post using a transaction
  Future<void> toggleLike(String postId, String userId) async {
    final postRef = _firestore.collection('forumPosts').doc(postId);
    return _firestore.runTransaction((transaction) async {
      // Check if post exists
      final postDoc = await transaction.get(postRef);
      if (!postDoc.exists) {
        throw Exception('Post not found');
      }

      List<String> likedBy =
          List<String>.from(postDoc.data()?['likedBy'] ?? []);
      if (likedBy.contains(userId)) {
        likedBy.remove(userId);
      } else {
        likedBy.add(userId);
      }

      transaction.update(postRef, {'likedBy': likedBy});
    });
  }
}
