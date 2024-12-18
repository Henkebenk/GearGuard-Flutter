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

extension CategoryEnumExtension on GuideCategoryModel {
  String get name {
    return toString().split('.').last;
  }

  static GuideCategoryModel fromString(String name) {
    return GuideCategoryModel.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => GuideCategoryModel.basicMaintenance,
    );
  }
}
