enum CategoryModel {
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

extension CategoryEnumExtension on CategoryModel {
  String get name {
    return toString().split('.').last;
  }

  static CategoryModel fromString(String name) {
    return CategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => CategoryModel.other,
    );
  }
}