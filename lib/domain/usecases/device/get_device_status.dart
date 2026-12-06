
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetDeviceStatus {
  const GetDeviceStatus(this._repository);

  final DeviceRepository _repository;

  Future<DeviceEntity?> call(String deviceId) async {
    final device = await _repository.getDeviceById(deviceId);
    return device;
  }
}
