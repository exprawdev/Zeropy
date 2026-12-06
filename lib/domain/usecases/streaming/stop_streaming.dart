
import '../../repositories/streaming_repository.dart';

class StopStreaming {
  const StopStreaming(this._repository);

  final StreamingRepository _repository;

  Future<void> call(String sessionId) {
    return _repository.stopStreaming(sessionId);
  }
}
