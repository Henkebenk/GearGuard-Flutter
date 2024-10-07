class ComponentModel {
  final int componentId;
  final String bikeId;
  final String userId;
  final String brand;
  final String model;
  final String category;
  final int mileage;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime lastUpdate;

  ComponentModel({
    required this.componentId,
    required this.bikeId,
    required this.userId,
    required this.brand,
    required this.model,
    required this.category,
    required this.mileage,
    this.imageUrl,
    required this.createdAt,
    required this.lastUpdate
  });

  Map<String, dynamic> toMap() {
    return {
      'componentId' : componentId,
      'bikeId' : bikeId,
      'userId' : userId,
      'brand': brand,
      'model': model,
      'type' : category,
      'mileage': mileage,
      'imageUrl': imageUrl,
      'createdAt' : createdAt,
      'lastUpdate' : lastUpdate
    };
  }

  factory ComponentModel.fromMap(Map<String, dynamic> map) {
    print("In bike.fromMap -> ${map['createdAt']}");  
    return ComponentModel(
      componentId: map['componentId'] ?? 0,
      bikeId: map['bikeId'] ?? 0,
      userId: map['userId'] ?? 'Unknown',
      brand: map['brand'] ?? 'Unknown',
      model: map['model'] ?? 'Unknown',
      category: map['category'] ?? 'Unknown',
      mileage: map['mileage'] ?? 0,
      imageUrl: map['imageUrl'],
      createdAt : map['createdAt'].toDate(),
      lastUpdate: map['lastUpdate'].toDate(),
    );
  }
}