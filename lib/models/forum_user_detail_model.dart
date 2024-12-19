/// Model representing the public infromation of users to be seen in the forum
class ForumUserDetailModel {
  final String displayName;
  final String imageUrl;

  // Constructor
  ForumUserDetailModel({
    required this.displayName,
    required this.imageUrl,
  });

  // Creates a forum user detail model from Firestore data
  factory ForumUserDetailModel.fromMap(Map<String, dynamic> data) {
    return ForumUserDetailModel(
      displayName: data['displayName'] ?? 'unknown',
      imageUrl: data['imageUrl'] ?? '',
    );
  }
}
