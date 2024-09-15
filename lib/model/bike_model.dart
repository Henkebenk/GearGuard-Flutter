class Bike {
  final String brand;
  final String model;
  final int mileage;
  final String? imageUrl;

  Bike({
    required this.brand,
    required this.model,
    required this.mileage,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'brand': brand,
      'model': model,
      'mileage': mileage,
      'imageUrl': imageUrl,
    };
  }

  factory Bike.fromMap(Map<String, dynamic> map) {
    return Bike(
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      mileage: map['mileage'] ?? 0,
      imageUrl: map['imageUrl'],
    );
  }
}