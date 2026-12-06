
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class RefreshDeviceStatus {
  const RefreshDeviceStatus(this._repository);

  final DeviceRepository _repository;

  Future<DeviceEntity?> call(String deviceId) async {
    await _repository.refreshDevices();
    return _repository.getDeviceById(deviceId);
  }
}
