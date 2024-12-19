import 'package:gearguard/models/comment_model.dart';
import 'package:gearguard/models/forum_category_model.dart';

/// Model representing a forum post
class ForumPostModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final ForumCategoryModel category;
  final DateTime createdAt;
  final List<String> likedBy;
  final List<CommentModel> comments;

  // Constructor
  ForumPostModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    this.likedBy = const [],
    this.comments = const [],
  });

  // Converts a forum post model to a map for Firestore storage
  factory ForumPostModel.fromMap(Map<String, dynamic> map, String id) {
    return ForumPostModel(
      id: id,
      userId: map['userId'],
      title: map['title'],
      content: map['content'],
      category: CategoryEnumExtension.fromString(map['category'] ?? ''),
      createdAt: map['createdAt'].toDate(),
      likedBy: List<String>.from(map['likedBy'] ?? []),
      comments: (map['comments'] as List<dynamic>?)
              ?.map((commentMap) => CommentModel.fromMap(commentMap))
              .toList() ??
          [],
    );
  }

  // Creates a forum post model from Firestore data
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'category': category.name,
      'createdAt': createdAt,
      'likedBy': likedBy,
      'comments': comments.map((comment) => comment.toMap()).toList(),
    };
  }
}
