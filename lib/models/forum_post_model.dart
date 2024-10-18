import 'package:gearguard/models/forum_category_model.dart';

class ForumPostModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final ForumCategoryModel category;
  final DateTime createdAt;

  ForumPostModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
  });
  
  factory ForumPostModel.fromMap(Map<String, dynamic> map, String id) {
    return ForumPostModel(
      id: id,
      userId: map['userId'],
      title: map['title'],
      content: map['content'],
      category: CategoryEnumExtension.fromString(map['category'] ?? ''),
      createdAt: map['createdAt'].toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'category': category.name,
      'createdAt': createdAt,
    };
  }
}
