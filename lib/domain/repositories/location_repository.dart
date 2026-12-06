
import '../entities/location_entity.dart';

abstract class LocationRepository {
  Future<LocationEntity?> getLatestLocation(String deviceId);

  Future<List<LocationEntity>> getLocationHistory(
    String deviceId, {
    DateTime? startTime,
    DateTime? endTime,
    int limit = 100,
  });

  Future<void> refreshLocation(String deviceId);
}
