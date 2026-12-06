
import '../../repositories/device_repository.dart';

class RefreshDevices {
  const RefreshDevices(this._repository);

  final DeviceRepository _repository;

  Future<void> call() {
    return _repository.refreshDevices();
  }
}
