
import '../entities/device_entity.dart';
import '../entities/pairing_entity.dart';

abstract class PairingRepository {
  Future<PairingEntity> createPairingCode();

  Future<PairingEntity?> getActivePairingCode();

  Future<void> disablePairingCode();

  Future<DeviceEntity> connectDeviceWithCode({
    required String code,
    required String deviceName,
  });
}
