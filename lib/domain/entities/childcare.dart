class Childcare {
  final String id;
  final String code;
  final String name;
  final String city;
  final String district;
  final String address;
  final String? phone;
  final String? type; // 公設民營 / 社區公共托育家園 / 私立
  final String? principal; // 負責人
  final int totalCapacity; // 核定收托人數
  final int currentCapacity; // 實際收托人數
  final int vacancy; // 剩餘空位（DB 自動計算）
  final String? evaluationResult; // 評鑑等級（優等/甲等/乙等...）
  final bool isQuasiPublic; // 準公共化資格
  final bool hasPenalty;
  final int penaltyCount;
  final String status; // active / closed
  final double? latitude;
  final double? longitude;

  const Childcare({
    required this.id,
    required this.code,
    required this.name,
    required this.city,
    required this.district,
    required this.address,
    this.phone,
    this.type,
    this.principal,
    this.totalCapacity = 0,
    this.currentCapacity = 0,
    this.vacancy = 0,
    this.evaluationResult,
    this.isQuasiPublic = false,
    this.hasPenalty = false,
    this.penaltyCount = 0,
    this.status = 'active',
    this.latitude,
    this.longitude,
  });
}
