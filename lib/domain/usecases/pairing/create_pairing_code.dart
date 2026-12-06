
import '../../entities/pairing_entity.dart';
import '../../repositories/pairing_repository.dart';

class CreatePairingCode {
  const CreatePairingCode(this._repository);

  final PairingRepository _repository;

  Future<PairingEntity> call() {
    return _repository.createPairingCode();
  }
}
