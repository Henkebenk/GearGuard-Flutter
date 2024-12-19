/// Model representing a comment on a post
class CommentModel {
  final String id;
  final String userId;
  final String content;
  final DateTime createdAt;
  final List<String> likedBy;

  // Constructor
  CommentModel({
    required this.id,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.likedBy = const [],
  });

  // Converts comment model to a map for Firestore storage
  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'],
      userId: map['userId'],
      content: map['content'],
      createdAt: map['createdAt'].toDate(),
      likedBy: List<String>.from(map['likedBy'] ?? []),
    );
  }

  // Creates a comment model from Firestore data
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'content': content,
      'createdAt': createdAt,
      'likedBy': likedBy,
    };
  }
}
