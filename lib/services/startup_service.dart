import 'package:gearguard/models/bike_model.dart';
import 'package:gearguard/models/user_model.dart';
import 'package:gearguard/repositories/bike_repository.dart';
import 'package:gearguard/repositories/user_repository.dart';
import 'package:gearguard/services/strava_service.dart';
import 'package:gearguard/utils/round_down_kilometers.dart';

/// Responsible for syncing bike data for strava users on startup
class StartupService {
  // Services and repositories
  final StravaService _stravaService;
  final UserRepository _userRepository;
  final BikeRepository _bikeRepository;

  // Constructor
  StartupService({
    required StravaService stravaService,
    required UserRepository userRepository,
    required BikeRepository bikeRepository,
  })  : _stravaService = stravaService,
        _userRepository = userRepository,
        _bikeRepository = bikeRepository;

  Future<void> handleUserSignIn(UserModel user) async {
    final userDetails = await _userRepository.getUser(user.uid);
    if (userDetails!.isStravaConnected) {
      fetchStravaBikes(user);
    }
  }

  // Strava functionality
  Future<void> fetchStravaBikes(UserModel user) async {
    await _stravaService.connectToStrava();
    await _syncStravaBikes(user.uid);
  }

  Future<void> _syncStravaBikes(String userId) async {
    if (!_stravaService.isAuthenticatedWithStrava) return;

    final stravaBikes = _stravaService.getAthleteBikes();
    final existingBikes = await _bikeRepository.getUserBikes(userId);

    for (var stravaBike in stravaBikes) {
      final existingBike = existingBikes
          .where((bike) => bike.id == stravaBike.id && bike.isStravaBike)
          .firstOrNull;

      if (existingBike != null) {
        BikeModel updatedBike = BikeModel(
            id: existingBike.id,
            userId: existingBike.userId,
            brand: existingBike.brand,
            model: existingBike.model,
            imageUrl: existingBike.imageUrl,
            year: existingBike.year,
            type: existingBike.type,
            mileage: roundDownKilometers(stravaBike.distance),
            createdAt: existingBike.createdAt,
            isStravaBike: existingBike.isStravaBike,
            lastUpdate: DateTime.now(),
            components: existingBike.components);
        await _bikeRepository.updateBike(existingBike.userId, updatedBike);
      }
    }
  }
}
