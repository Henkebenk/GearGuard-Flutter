import 'model.dart';

class BikeListViewModel {
  BikeList _bikeList;

  BikeListViewModel(this._bikeList);

  List<Bike> get bikes => _bikeList.bikes;

  void addBike(Bike bike) {
    _bikeList.bikes.add(bike);
  }

  BikeList getBikes() {
    return _bikeList;
  }

  int getBikeCount() {
    return _bikeList.bikes.length;
  }
}