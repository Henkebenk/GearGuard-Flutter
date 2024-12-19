/// Enum representing different categories of guide topics
enum GuideCategoryModel {
  all,
  basicMaintenance,
  componentRepair,
  bikeSetup,
  troubleshooting,
  toolsAndEquipment,
  safetyAndChecks,
  upgrades,
  cleaning,
  seasonal,
  emergency;
}

// Extended functionality for converting a string to a category enum
extension CategoryEnumExtension on GuideCategoryModel {
  static GuideCategoryModel fromString(String name) {
    return GuideCategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => GuideCategoryModel.basicMaintenance,
    );
  }
}
