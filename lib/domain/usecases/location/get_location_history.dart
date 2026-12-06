
import '../../entities/location_entity.dart';
import '../../repositories/location_repository.dart';

class GetLocationHistory {
  const GetLocationHistory(this._repository);

  final LocationRepository _repository;

  Future<List<LocationEntity>> call(
    String deviceId, {
    DateTime? startTime,
    DateTime? endTime,
    int limit = 100,
  }) {
    return _repository.getLocationHistory(
      deviceId,
      startTime: startTime,
      endTime: endTime,
      limit: limit,
    );
  }
}
