
import '../../domain/entities/streaming_entity.dart' as entity;
import '../../models/streaming_model.dart' as model;

class StreamingMapper {
  const StreamingMapper._();

  static entity.StreamingEntity toEntity(
    model.StreamingModel streaming,
  ) {
    return entity.StreamingEntity(
      sessionId: streaming.sessionId ?? streaming.id,
      deviceId: streaming.deviceId,
      protocol: _toEntityProtocol(streaming.protocol),
      status: _toEntityStatus(streaming.status),
      streamUrl: streaming.streamUrl,
      startedAt: streaming.startedAt,
      endedAt: streaming.stoppedAt,
      errorMessage: streaming.errorMessage,
    );
  }

  static entity.StreamingProtocol _toEntityProtocol(
    model.StreamingProtocol protocol,
  ) {
    switch (protocol) {
      case model.StreamingProtocol.webrtc:
        return entity.StreamingProtocol.webRTC;
      case model.StreamingProtocol.hls:
        return entity.StreamingProtocol.hls;
      case model.StreamingProtocol.unknown:
        return entity.StreamingProtocol.unknown;
    }
  }

  static entity.StreamingStatus _toEntityStatus(
    model.StreamingStatus status,
  ) {
    switch (status) {
      case model.StreamingStatus.idle:
        return entity.StreamingStatus.idle;

      case model.StreamingStatus.requesting:
      case model.StreamingStatus.connecting:
        return entity.StreamingStatus.connecting;

      case model.StreamingStatus.connected:
      case model.StreamingStatus.streaming:
        return entity.StreamingStatus.connected;

      case model.StreamingStatus.reconnecting:
        return entity.StreamingStatus.reconnecting;

      case model.StreamingStatus.stopped:
        return entity.StreamingStatus.ended;

      case model.StreamingStatus.failed:
        return entity.StreamingStatus.failed;

      case model.StreamingStatus.unknown:
        return entity.StreamingStatus.disconnected;
    }
  }
}
