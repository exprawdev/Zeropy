
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetDeviceById {
  const GetDeviceById(this._repository);

  final DeviceRepository _repository;

  Future<DeviceEntity?> call(String deviceId) {
    return _repository.getDeviceById(deviceId);
  }
}
