
import '../../domain/entities/streaming_entity.dart';

class StreamingRequestDto {
  const StreamingRequestDto({
    required this.deviceId,
    required this.protocol,
  });

  final String deviceId;
  final StreamingProtocol protocol;

  Map<String, dynamic> toJson() {
    if (deviceId.trim().isEmpty) {
      throw ArgumentError('Device ID cannot be empty.');
    }

    final protocolName = switch (protocol) {
      StreamingProtocol.webRTC => 'webrtc',
      StreamingProtocol.hls => 'hls',
      StreamingProtocol.unknown =>
        throw ArgumentError('Unsupported streaming protocol.'),
    };

    return {
      'device_id': deviceId,
      'protocol': protocolName,
    };
  }
}
