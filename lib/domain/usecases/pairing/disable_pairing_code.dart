
import '../../repositories/pairing_repository.dart';

class DisablePairingCode {
  const DisablePairingCode(this._repository);

  final PairingRepository _repository;

  Future<void> call() {
    return _repository.disablePairingCode();
  }
}
