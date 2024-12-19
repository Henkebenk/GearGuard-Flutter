/// Enum representing different categories of bike components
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

// Extended functionality for converting a string to a category enum
extension CategoryEnumExtension on ComponentCategoryModel {
  static ComponentCategoryModel fromString(String name) {
    return ComponentCategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => ComponentCategoryModel.other,
    );
  }
}
