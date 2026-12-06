
import '../entities/streaming_entity.dart';

abstract class StreamingRepository {
  Future<StreamingEntity> startStreaming({
    required String deviceId,
    required StreamingProtocol protocol,
  });

  Future<StreamingEntity?> getStreamingSession(String sessionId);

  Future<List<StreamingEntity>> getActiveStreams();

  Future<void> stopStreaming(String sessionId);

  Future<void> reconnectStreaming(String sessionId);
}
