
class PairingEntity {
  const PairingEntity({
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

  bool get isActive => !isDisabled && !isExpired;
}
