
import '../../entities/location_entity.dart';
import '../../repositories/location_repository.dart';

class GetLatestLocation {
  const GetLatestLocation(this._repository);

  final LocationRepository _repository;

  Future<LocationEntity?> call(String deviceId) {
    return _repository.getLatestLocation(deviceId);
  }
}
