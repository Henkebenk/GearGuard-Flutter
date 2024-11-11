enum ComponentCategoryModel {
  accessories,
  brakeCable,
  brakeCaliper,
  brakeLever,
  brakeDisc,
  brakePad,
  chain,
  chainring,
  cassette,
  derailleur,
  electricalComponents,
  fork,
  frame,
  handlebars,
  hub,
  lighting,
  other,
  pedals,
  rim,
  saddle,
  spokes,
  tires,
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
