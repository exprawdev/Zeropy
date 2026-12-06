
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetOfflineDevices {
  const GetOfflineDevices(this._repository);

  final DeviceRepository _repository;

  Future<List<DeviceEntity>> call() async {
    final devices = await _repository.getDevices();

    return devices
        .where((device) => device.isOffline)
        .toList();
  }
}
