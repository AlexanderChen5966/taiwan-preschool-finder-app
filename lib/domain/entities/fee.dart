class Fee {
  final String id;
  final String preschoolId;
  final String schoolYear;
  final String ageGroup;
  final String feeItem;
  final String? period;
  final int? halfDay1st;
  final int? fullDay1st;
  final int? halfDay2nd;
  final int? fullDay2nd;

  const Fee({
    required this.id,
    required this.preschoolId,
    required this.schoolYear,
    required this.ageGroup,
    required this.feeItem,
    this.period,
    this.halfDay1st,
    this.fullDay1st,
    this.halfDay2nd,
    this.fullDay2nd,
  });
}
