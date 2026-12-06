
import '../../repositories/streaming_repository.dart';

class ReconnectStreaming {
  const ReconnectStreaming(this._repository);

  final StreamingRepository _repository;

  Future<void> call(String sessionId) {
    return _repository.reconnectStreaming(sessionId);
  }
}
