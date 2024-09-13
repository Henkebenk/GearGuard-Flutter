class Bike {
  final String brand;
  final String model;
  final String mileage;
  final String image;

  Bike({
    required this.brand,
    required this.model,
    required this.mileage,
    required this.image,
  });
}

class BikeList {
  List<Bike> bikes = [
    Bike(brand: 'Trek', model: 'Roscoe 7', mileage: '420', image: 'roscoe7'), 
    Bike(brand: 'Trek', model: 'FX Sport 6', mileage: '245', image: 'fxsport6')
    ];
}