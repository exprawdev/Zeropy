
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
    return status == StreamingStatus.connected ||
        status == StreamingStatus.streaming ||
        status == StreamingStatus.reconnecting;
  }

  factory StreamingModel.fromJson(Map<String, dynamic> json) {
    return StreamingModel(
      id: json['id'] as String? ?? '',
      deviceId: json['device_id'] as String? ?? '',
      protocol: _parseProtocol(json['protocol'] as String?),
      status: _parseStatus(json['status'] as String?),
      streamUrl: json['stream_url'] as String?,
      sessionId: json['session_id'] as String?,
      startedAt: _parseDate(json['started_at']),
      stoppedAt: _parseDate(json['stopped_at']),
      errorMessage: json['error_message'] as String?,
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

  static StreamingProtocol _parseProtocol(String? value) {
    return StreamingProtocol.values.firstWhere(
      (protocol) => protocol.name == value,
      orElse: () => StreamingProtocol.unknown,
    );
  }

  static StreamingStatus _parseStatus(String? value) {
    return StreamingStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => StreamingStatus.unknown,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
