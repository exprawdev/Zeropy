
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetDevicesWithLowBattery {
  const GetDevicesWithLowBattery(this._repository);

  final DeviceRepository _repository;

  Future<List<DeviceEntity>> call({
    int threshold = 20,
  }) async {
    final devices = await _repository.getDevices();

    return devices.where((device) {
      final batteryLevel = device.batteryLevel;

      return device.hasBatteryInformation &&
          batteryLevel! <= threshold;
    }).toList();
  }
}
