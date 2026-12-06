
import '../../entities/streaming_entity.dart';
import '../../repositories/streaming_repository.dart';

class GetStreamingStatus {
  const GetStreamingStatus(this._repository);

  final StreamingRepository _repository;

  Future<StreamingEntity?> call(String sessionId) {
    return _repository.getStreamingSession(sessionId);
  }
}
