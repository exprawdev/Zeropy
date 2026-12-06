
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetDevicesByStatus {
  const GetDevicesByStatus(this._repository);

  final DeviceRepository _repository;

  Future<List<DeviceEntity>> call(
    DeviceConnectionStatus status,
  ) async {
    final devices = await _repository.getDevices();

    return devices
        .where((device) => device.status == status)
        .toList();
  }
}
