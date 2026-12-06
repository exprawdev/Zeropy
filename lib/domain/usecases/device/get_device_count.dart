
import '../../repositories/device_repository.dart';

class GetDeviceCount {
  const GetDeviceCount(this._repository);

  final DeviceRepository _repository;

  Future<int> call() async {
    final devices = await _repository.getDevices();
    return devices.length;
  }
}
