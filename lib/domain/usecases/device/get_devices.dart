
import '../../entities/device_entity.dart';
import '../../repositories/device_repository.dart';

class GetDevices {
  const GetDevices(this._repository);

  final DeviceRepository _repository;

  Future<List<DeviceEntity>> call() {
    return _repository.getDevices();
  }
}
