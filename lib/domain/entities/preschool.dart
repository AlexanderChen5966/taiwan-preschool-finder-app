class Preschool {
  final String id;
  final String code;
  final String name;
  final String city;
  final String district;
  final String address;
  final String? phone;
  final String? type; // 公立 / 非營利 / 準公共 / 私立
  final int? capacity;
  final String? principal; // 負責人
  final bool hasPenalty;
  final int penaltyCount;
  final double? latitude;
  final double? longitude;

  const Preschool({
    required this.id,
    required this.code,
    required this.name,
    required this.city,
    required this.district,
    required this.address,
    this.phone,
    this.type,
    this.capacity,
    this.principal,
    this.hasPenalty = false,
    this.penaltyCount = 0,
    this.latitude,
    this.longitude,
  });
}
