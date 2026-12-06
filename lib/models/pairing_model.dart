
enum PairingStatus {
  pending,
  approved,
  rejected,
  expired,
  cancelled,
  unknown,
}

class PairingModel {
  const PairingModel({
    required this.id,
    required this.code,
    this.createdAt,
    this.expiresAt,
    this.disabledAt,
  });

  final String id;
  final String code;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? disabledAt;

  bool get isDisabled => disabledAt != null;

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  factory PairingModel.fromJson(Map<String, dynamic> json) {
    return PairingModel(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      createdAt: _parseDate(json['created_at']),
      expiresAt: _parseDate(json['expires_at']),
      disabledAt: _parseDate(json['disabled_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'expires_at': expiresAt?.toUtc().toIso8601String(),
      'disabled_at': disabledAt?.toUtc().toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

class PairingRequestModel {
  const PairingRequestModel({
    required this.id,
    required this.deviceName,
    this.status = PairingStatus.unknown,
    this.createdAt,
    this.approvedAt,
    this.rejectedAt,
  });

  final String id;
  final String deviceName;
  final PairingStatus status;
  final DateTime? createdAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;

  factory PairingRequestModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PairingRequestModel(
      id: json['id'] as String? ?? '',
      deviceName: json['device_name'] as String? ?? 'Unknown Device',
      status: _parseStatus(json['status'] as String?),
      createdAt: _parseDate(json['created_at']),
      approvedAt: _parseDate(json['approved_at']),
      rejectedAt: _parseDate(json['rejected_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_name': deviceName,
      'status': status.name,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'approved_at': approvedAt?.toUtc().toIso8601String(),
      'rejected_at': rejectedAt?.toUtc().toIso8601String(),
    };
  }

  static PairingStatus _parseStatus(String? value) {
    return PairingStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => PairingStatus.unknown,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
