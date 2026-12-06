
import '../../repositories/device_repository.dart';

class UpdateDeviceName {
  const UpdateDeviceName(this._repository);

  final DeviceRepository _repository;

  Future<void> call({
    required String deviceId,
    required String deviceName,
  }) {
    return _repository.updateDeviceName(
      deviceId: deviceId,
      deviceName: deviceName,
    );
  }
}
