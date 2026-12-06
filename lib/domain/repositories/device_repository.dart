
import '../entities/device_entity.dart';

abstract class DeviceRepository {
  Future<List<DeviceEntity>> getDevices();

  Future<DeviceEntity?> getDeviceById(String deviceId);

  Future<DeviceEntity> updateDevice(
    String deviceId, {
    String? deviceName,
  });

  Future<void> removeDevice(String deviceId);

  Future<void> refreshDevices();
}
