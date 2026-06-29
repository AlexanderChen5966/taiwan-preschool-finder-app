class Penalty {
  final String id;
  final String preschoolId;
  final String penaltyDate;
  final String penaltyType;
  final String? violationLaw;
  final int? penaltyAmount;
  final String? responsiblePerson;
  final String? description;
  final String? sourceUrl;

  // 嵌入的園所摘要（首頁 feed 用）
  final String? preschoolName;
  final String? preschoolCity;
  final String? preschoolDistrict;

  const Penalty({
    required this.id,
    required this.preschoolId,
    required this.penaltyDate,
    required this.penaltyType,
    this.violationLaw,
    this.penaltyAmount,
    this.responsiblePerson,
    this.description,
    this.sourceUrl,
    this.preschoolName,
    this.preschoolCity,
    this.preschoolDistrict,
  });
}
