
enum StreamingProtocol {
  webRTC,
  hls,
  unknown,
}

enum StreamingStatus {
  idle,
  connecting,
  connected,
  reconnecting,
  disconnected,
  failed,
  ended,
}

class StreamingEntity {
  const StreamingEntity({
    required this.sessionId,
    required this.deviceId,
    required this.protocol,
    required this.status,
    this.streamUrl,
    this.startedAt,
    this.endedAt,
    this.errorMessage,
  });

  final String sessionId;
  final String deviceId;
  final StreamingProtocol protocol;
  final StreamingStatus status;
  final String? streamUrl;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? errorMessage;

  bool get isActive {
    return status == StreamingStatus.connecting ||
        status == StreamingStatus.connected ||
        status == StreamingStatus.reconnecting;
  }

  bool get isConnected {
    return status == StreamingStatus.connected;
  }

  bool get hasStreamUrl {
    return streamUrl != null && streamUrl!.trim().isNotEmpty;
  }

  bool get isWebRTC {
    return protocol == StreamingProtocol.webRTC;
  }

  bool get isHLS {
    return protocol == StreamingProtocol.hls;
  }
}
