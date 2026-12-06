
import '../../domain/entities/streaming_entity.dart';

class StreamingRequestDto {
  const StreamingRequestDto({
    required this.deviceId,
    required this.protocol,
  });

  final String deviceId;
  final StreamingProtocol protocol;

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'protocol': _protocolName,
    };
  }

  String get _protocolName {
    switch (protocol) {
      case StreamingProtocol.webRTC:
        return 'webrtc';
      case StreamingProtocol.hls:
        return 'hls';
      case StreamingProtocol.unknown:
        return 'unknown';
    }
  }
}
