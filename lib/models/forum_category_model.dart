/// Enum representing different categories of forum topics
enum ForumCategoryModel {
  all,
  general,
  maintenance,
  components,
  bikes,
  diyRepairs,
  upgrades,
  support,
  other,
}

// Extended functionality for converting a string to a category enum
extension CategoryEnumExtension on ForumCategoryModel {
  static ForumCategoryModel fromString(String name) {
    return ForumCategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => ForumCategoryModel.other,
    );
  }
}
