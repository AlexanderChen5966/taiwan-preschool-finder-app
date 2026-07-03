class ChildcarePenalty {
  final String id;
  final String? childcareId; // 可 NULL：未比對到名冊的裁罰仍保留顯示
  final String institutionName; // 裁罰來源的原始機構名稱
  final String penaltyDate;
  final String violationLaw;
  final int? penaltyAmount;
  final String? penaltyType;
  final String? description;
  final String? responsiblePerson; // 行為人/負責人
  final bool isUnregistered; // 未立案機構（高價值警示）
  final String? sourceUrl;

  // 嵌入的中心摘要（feed 用；未比對到時為 null）
  final String? centerName;
  final String? centerCity;
  final String? centerDistrict;

  const ChildcarePenalty({
    required this.id,
    this.childcareId,
    required this.institutionName,
    required this.penaltyDate,
    required this.violationLaw,
    this.penaltyAmount,
    this.penaltyType,
    this.description,
    this.responsiblePerson,
    this.isUnregistered = false,
    this.sourceUrl,
    this.centerName,
    this.centerCity,
    this.centerDistrict,
  });

  /// 是否已比對到立案名冊（可點進中心詳情）
  bool get isMatched => childcareId != null;
}
