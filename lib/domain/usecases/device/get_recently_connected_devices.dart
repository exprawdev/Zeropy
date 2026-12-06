
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetRecentlyConnectedDevices {
  const GetRecentlyConnectedDevices(this._repository);

  final DeviceRepository _repository;

  Future<List<DeviceEntity>> call() async {
    final devices = await _repository.getDevices();

    final connectedDevices = devices
        .where((device) => device.connectedAt != null)
        .toList();

    connectedDevices.sort(
      (a, b) => b.connectedAt!.compareTo(a.connectedAt!),
    );

    return connectedDevices;
  }
}
