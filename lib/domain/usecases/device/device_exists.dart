
import '../../repositories/device_repository.dart';

class DeviceExists {
  const DeviceExists(this._repository);

  final DeviceRepository _repository;

  Future<bool> call(String deviceId) async {
    final device = await _repository.getDeviceById(deviceId);
    return device != null;
  }
}
