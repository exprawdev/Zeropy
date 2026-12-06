
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetDevicesByPlatform {
  const GetDevicesByPlatform(this._repository);

  final DeviceRepository _repository;

  Future<List<DeviceEntity>> call(String platform) async {
    final devices = await _repository.getDevices();

    final normalizedPlatform = platform.trim().toLowerCase();

    return devices.where((device) {
      return device.platform?.trim().toLowerCase() ==
          normalizedPlatform;
    }).toList();
  }
}
