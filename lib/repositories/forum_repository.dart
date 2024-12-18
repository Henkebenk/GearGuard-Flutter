import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_post_model.dart';

class ForumRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addPost(ForumPostModel post) async {
    await _firestore.collection('forumPosts').add(post.toMap());
  }

  Stream<List<ForumPostModel>> getPosts() {
    return _firestore
        .collection('forumPosts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              print("Post ID: ${doc.id}"); // Debug print
              return ForumPostModel.fromMap(doc.data(), doc.id);
            }).toList());
  }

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

  Stream<ForumPostModel> getPostById(String postId) {
    return _firestore
        .collection('forumPosts')
        .doc(postId)
        .snapshots()
        .map((doc) => ForumPostModel.fromMap(doc.data()!, doc.id));
  }

  Future<void> addComment(String postId, CommentModel comment) async {
    final postRef = _firestore.collection('forumPosts').doc(postId);

    return _firestore.runTransaction((transaction) async {
      final postDoc = await transaction.get(postRef);

      if (!postDoc.exists) {
        throw Exception('Post not found');
      }

      List<Map<String, dynamic>> comments =
          List<Map<String, dynamic>>.from(postDoc.data()?['comments'] ?? []);

      comments.add(comment.toMap());

      transaction.update(postRef, {'comments': comments});
    });
  }

  Future<void> toggleLike(String postId, String userId) async {
    final postRef = _firestore.collection('forumPosts').doc(postId);

    return _firestore.runTransaction((transaction) async {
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
