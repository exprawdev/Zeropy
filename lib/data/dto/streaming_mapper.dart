
import '../../domain/entities/streaming_entity.dart';
import '../../models/streaming_model.dart';

class StreamingMapper {
  const StreamingMapper._();

  static StreamingEntity toEntity(StreamingModel model) {
    return StreamingEntity(
      sessionId: model.sessionId ?? model.id,
      deviceId: model.deviceId,
      protocol: _toEntityProtocol(model.protocol),
      status: _toEntityStatus(model.status),
      streamUrl: model.streamUrl,
      startedAt: model.startedAt,
      endedAt: model.stoppedAt,
      errorMessage: model.errorMessage,
    );
  }

  static StreamingProtocol _toEntityProtocol(
    StreamingProtocol modelProtocol,
  ) {
    switch (modelProtocol) {
      case StreamingProtocol.webrtc:
        return StreamingProtocol.webRTC;
      case StreamingProtocol.hls:
        return StreamingProtocol.hls;
      case StreamingProtocol.unknown:
        return StreamingProtocol.unknown;
    }
  }

  static StreamingStatus _toEntityStatus(
    StreamingStatus modelStatus,
  ) {
    switch (modelStatus) {
      case StreamingStatus.idle:
        return StreamingStatus.idle;
      case StreamingStatus.requesting:
      case StreamingStatus.connecting:
        return StreamingStatus.connecting;
      case StreamingStatus.connected:
      case StreamingStatus.streaming:
        return StreamingStatus.connected;
      case StreamingStatus.reconnecting:
        return StreamingStatus.reconnecting;
      case StreamingStatus.stopped:
        return StreamingStatus.ended;
      case StreamingStatus.failed:
        return StreamingStatus.failed;
      case StreamingStatus.unknown:
        return StreamingStatus.disconnected;
    }
  }
}
