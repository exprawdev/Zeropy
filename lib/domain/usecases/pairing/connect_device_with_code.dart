
import '../../entities/device_entity.dart';
import '../../repositories/pairing_repository.dart';

class ConnectDeviceWithCode {
  const ConnectDeviceWithCode(this._repository);

  final PairingRepository _repository;

  Future<DeviceEntity> call({
    required String code,
    required String deviceName,
  }) {
    return _repository.connectDeviceWithCode(
      code: code.trim(),
      deviceName: deviceName.trim(),
    );
  }
}
