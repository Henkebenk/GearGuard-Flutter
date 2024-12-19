import 'package:gearguard/models/guide_category_model.dart';

/// Model representing a guide
class GuideModel {
  final String id;
  final String author;
  final String title;
  final String content;
  final GuideCategoryModel category;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int difficulty;
  final int timeLength;

  // Constructor
  GuideModel({
    required this.id,
    required this.author,
    required this.title,
    required this.content,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    required this.difficulty,
    required this.timeLength,
  });

  // Creates a guide model from Firestore data
  factory GuideModel.fromMap(Map<String, dynamic> map, String id) {
    return GuideModel(
      id: id,
      author: map['author'],
      title: map['title'],
      content: map['content'].replaceAll("\\n", "\n"),
      category: CategoryEnumExtension.fromString(map['category'] ?? ''),
      tags: List<String>.from(map['tags']),
      createdAt: map['createdAt'].toDate(),
      updatedAt: map['updatedAt'].toDate(),
      difficulty: map['difficulty'],
      timeLength: map['timeLength'],
    );
  }
}
