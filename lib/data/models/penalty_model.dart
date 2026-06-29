import '../../domain/entities/penalty.dart';

class PenaltyModel extends Penalty {
  const PenaltyModel({
    required super.id,
    required super.preschoolId,
    required super.penaltyDate,
    required super.penaltyType,
    super.violationLaw,
    super.penaltyAmount,
    super.responsiblePerson,
    super.description,
    super.sourceUrl,
    super.preschoolName,
    super.preschoolCity,
    super.preschoolDistrict,
  });

  factory PenaltyModel.fromJson(Map<String, dynamic> json) {
    // 嵌入的園所資料（首頁 feed 用，PostgREST join）
    final preschoolData = json['preschools'];
    String? preschoolName;
    String? preschoolCity;
    String? preschoolDistrict;
    if (preschoolData is Map) {
      preschoolName = preschoolData['name'] as String?;
      preschoolCity = preschoolData['city'] as String?;
      preschoolDistrict = preschoolData['area'] as String?;
    }

    return PenaltyModel(
      id: json['id'] as String,
      preschoolId: json['preschool_id'] as String,
      penaltyDate: json['penalty_date'] as String,
      penaltyType: json['penalty_type'] as String? ?? '',
      violationLaw: json['violation_law'] as String?,
      penaltyAmount: json['penalty_amount'] as int?,
      responsiblePerson: json['responsible_person'] as String?,
      description: json['description'] as String?,
      sourceUrl: json['source_url'] as String?,
      preschoolName: preschoolName,
      preschoolCity: preschoolCity,
      preschoolDistrict: preschoolDistrict,
    );
  }
}
