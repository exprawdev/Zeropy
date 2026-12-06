
import '../domain/entities/streaming_entity.dart';
import '../domain/usecases/streaming/streaming_usecases.dart';

class StreamingService {
  const StreamingService(this._useCases);

  final StreamingUseCases _useCases;

  Future<StreamingEntity> start({
    required String deviceId,
    required StreamingProtocol protocol,
  }) {
    return _useCases.startStreaming(
      deviceId: deviceId,
      protocol: protocol,
    );
  }

  Future<StreamingEntity?> getSession(String sessionId) {
    return _useCases.getStreamingSession(sessionId);
  }

  Future<StreamingEntity?> getStatus(String sessionId) {
    return _useCases.getStreamingStatus(sessionId);
  }

  Future<List<StreamingEntity>> getActiveStreams() {
    return _useCases.getActiveStreams();
  }

  Future<void> stop(String sessionId) {
    return _useCases.stopStreaming(sessionId);
  }

  Future<void> reconnect(String sessionId) {
    return _useCases.reconnectStreaming(sessionId);
  }
}
