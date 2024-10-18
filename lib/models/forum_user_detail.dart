class ForumUserDetail{
    final String displayName;
    final String imageUrl;

    ForumUserDetail({
      required this.displayName,
      required this.imageUrl,
    });

    factory ForumUserDetail.fromMap(Map<String, dynamic> data) {
    return ForumUserDetail(
      displayName: data['displayName'] ?? 'unknown',
      imageUrl: data['imageUrl'] ?? '',
    );
  }
}