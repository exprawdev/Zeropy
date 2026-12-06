
enum StreamingProtocol {
  webrtc,
  hls,
  unknown,
}

enum StreamingStatus {
  idle,
  requesting,
  connecting,
  connected,
  streaming,
  reconnecting,
  stopped,
  failed,
  unknown,
}

class StreamingModel {
  const StreamingModel({
    required this.id,
    required this.deviceId,
    this.protocol = StreamingProtocol.unknown,
    this.status = StreamingStatus.idle,
    this.streamUrl,
    this.sessionId,
    this.startedAt,
    this.stoppedAt,
    this.errorMessage,
  });

  final String id;
  final String deviceId;
  final StreamingProtocol protocol;
  final StreamingStatus status;
  final String? streamUrl;
  final String? sessionId;
  final DateTime? startedAt;
  final DateTime? stoppedAt;
  final String? errorMessage;

  bool get isActive {
    return status == StreamingStatus.requesting ||
        status == StreamingStatus.connecting ||
        status == StreamingStatus.connected ||
        status == StreamingStatus.streaming ||
        status == StreamingStatus.reconnecting;
  }

  factory StreamingModel.fromJson(Map<String, dynamic> json) {
    final sessionId = _readString(json['session_id']);
    final id = _readString(json['id']) ?? sessionId ?? '';

    return StreamingModel(
      id: id,
      sessionId: sessionId,
      deviceId: _readString(json['device_id']) ?? '',
      protocol: _parseProtocol(json['protocol']),
      status: _parseStatus(json['status']),
      streamUrl: _readString(json['stream_url']),
      startedAt: _parseDate(json['started_at']),
      stoppedAt: _parseDate(json['stopped_at']),
      errorMessage: _readString(json['error_message']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_id': deviceId,
      'protocol': protocol.name,
      'status': status.name,
      'stream_url': streamUrl,
      'session_id': sessionId,
      'started_at': startedAt?.toUtc().toIso8601String(),
      'stopped_at': stoppedAt?.toUtc().toIso8601String(),
      'error_message': errorMessage,
    };
  }

  static String? _readString(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static StreamingProtocol _parseProtocol(dynamic value) {
    switch (_readString(value)?.toLowerCase()) {
      case 'webrtc':
        return StreamingProtocol.webrtc;
      case 'hls':
        return StreamingProtocol.hls;
      default:
        return StreamingProtocol.unknown;
    }
  }

  static StreamingStatus _parseStatus(dynamic value) {
    switch (_readString(value)?.toLowerCase()) {
      case 'idle':
        return StreamingStatus.idle;
      case 'requesting':
        return StreamingStatus.requesting;
      case 'connecting':
        return StreamingStatus.connecting;
      case 'connected':
        return StreamingStatus.connected;
      case 'streaming':
        return StreamingStatus.streaming;
      case 'reconnecting':
        return StreamingStatus.reconnecting;
      case 'stopped':
        return StreamingStatus.stopped;
      case 'failed':
        return StreamingStatus.failed;
      default:
        return StreamingStatus.unknown;
    }
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
