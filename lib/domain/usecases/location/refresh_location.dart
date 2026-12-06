
import '../../repositories/location_repository.dart';

class RefreshLocation {
  const RefreshLocation(this._repository);

  final LocationRepository _repository;

  Future<void> call(String deviceId) {
    return _repository.refreshLocation(deviceId);
  }
}
