
import '../../entities/pairing_entity.dart';
import '../../repositories/pairing_repository.dart';

class GetActivePairingCode {
  const GetActivePairingCode(this._repository);

  final PairingRepository _repository;

  Future<PairingEntity?> call() {
    return _repository.getActivePairingCode();
  }
}
