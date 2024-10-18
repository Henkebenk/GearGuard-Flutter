enum ComponentCategoryModel {
  chain,
  tire,
  fork,
  derailleur,
  brakePad,
  brakeDisc,
  brakeLever,
  pedals,
  other,
}

extension CategoryEnumExtension on ComponentCategoryModel {
  String get name {
    return toString().split('.').last;
  }

  static ComponentCategoryModel fromString(String name) {
    return ComponentCategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => ComponentCategoryModel.other,
    );
  }
}