
import '../../repositories/device_repository.dart';

class RemoveDevice {
  const RemoveDevice(this._repository);

  final DeviceRepository _repository;

  Future<void> call(String deviceId) {
    return _repository.removeDevice(deviceId);
  }
}
