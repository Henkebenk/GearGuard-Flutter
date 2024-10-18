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

extension CategoryEnumExtension on ForumCategoryModel {
  String get name {
    return toString().split('.').last;
  }

  static ForumCategoryModel fromString(String name) {
    return ForumCategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => ForumCategoryModel.other,
    );
  }
}