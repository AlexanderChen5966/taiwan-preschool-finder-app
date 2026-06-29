import '../../domain/entities/fee.dart';

class FeeModel extends Fee {
  const FeeModel({
    required super.id,
    required super.preschoolId,
    required super.schoolYear,
    required super.ageGroup,
    required super.feeItem,
    super.period,
    super.halfDay1st,
    super.fullDay1st,
    super.halfDay2nd,
    super.fullDay2nd,
  });

  factory FeeModel.fromJson(Map<String, dynamic> json) {
    return FeeModel(
      id: json['id'] as String,
      preschoolId: json['preschool_id'] as String,
      schoolYear: json['school_year'] as String? ?? '',
      ageGroup: json['age_group'] as String? ?? '',
      feeItem: json['fee_item'] as String? ?? '',
      period: json['period'] as String?,
      halfDay1st: json['half_day_1st'] as int?,
      fullDay1st: json['full_day_1st'] as int?,
      halfDay2nd: json['half_day_2nd'] as int?,
      fullDay2nd: json['full_day_2nd'] as int?,
    );
  }
}
