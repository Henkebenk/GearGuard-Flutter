import 'package:cloud_firestore/cloud_firestore.dart';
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
        .map((snapshot) => snapshot.docs
            .map((doc) => ForumPostModel.fromMap(doc.data(), doc.id))
            .toList());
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
}
