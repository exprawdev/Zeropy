
import '../entities/device_entity.dart';
import '../entities/pairing_entity.dart';

abstract class PairingRepository {
  Future<PairingEntity> createPairingCode();

  Future<PairingEntity?> getActivePairingCode();

  Future<void> disablePairingCode();

  Future<List<PairingEntity>> getPairingRequests();

  Future<DeviceEntity> approvePairingRequest(String requestId);

  Future<void> rejectPairingRequest(String requestId);

  Future<void> cancelPairingRequest(String requestId);
}
