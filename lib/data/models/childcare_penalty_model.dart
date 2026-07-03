import '../../domain/entities/childcare_penalty.dart';

class ChildcarePenaltyModel extends ChildcarePenalty {
  const ChildcarePenaltyModel({
    required super.id,
    super.childcareId,
    required super.institutionName,
    required super.penaltyDate,
    required super.violationLaw,
    super.penaltyAmount,
    super.penaltyType,
    super.description,
    super.responsiblePerson,
    super.isUnregistered,
    super.sourceUrl,
    super.centerName,
    super.centerCity,
    super.centerDistrict,
  });

  factory ChildcarePenaltyModel.fromJson(Map<String, dynamic> json) {
    final center = json['childcare_centers'] as Map<String, dynamic>?;
    return ChildcarePenaltyModel(
      id: json['id'] as String,
      childcareId: json['childcare_id'] as String?,
      institutionName: json['institution_name'] as String? ?? '',
      penaltyDate: json['penalty_date'] as String? ?? '',
      violationLaw: json['violation_law'] as String? ?? '',
      penaltyAmount: json['penalty_amount'] as int?,
      penaltyType: json['penalty_type'] as String?,
      description: json['description'] as String?,
      responsiblePerson: json['responsible_person'] as String?,
      isUnregistered: json['is_unregistered'] as bool? ?? false,
      sourceUrl: json['source_url'] as String?,
      centerName: center?['name'] as String?,
      centerCity: center?['city'] as String?,
      centerDistrict: center?['area'] as String?,
    );
  }
}
