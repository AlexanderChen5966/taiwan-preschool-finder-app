class PenaltyFilter {
  final String city;
  final List<String> districts;
  final List<int> years;

  const PenaltyFilter({
    this.city = '',
    this.districts = const [],
    this.years = const [],
  });

  PenaltyFilter copyWith({
    String? city,
    List<String>? districts,
    List<int>? years,
  }) =>
      PenaltyFilter(
        city: city ?? this.city,
        districts: districts ?? this.districts,
        years: years ?? this.years,
      );

  bool get isEmpty => city.isEmpty && districts.isEmpty && years.isEmpty;

  int get activeCount =>
      (city.isNotEmpty ? 1 : 0) + districts.length + years.length;

  List<({String label, String key})> get activeLabels {
    final result = <({String label, String key})>[];
    if (city.isNotEmpty) {
      final String label;
      if (districts.isEmpty) {
        label = city;
      } else if (districts.length == 1) {
        label = '$city · ${districts.first}';
      } else {
        label = '$city · ${districts.length} 個區';
      }
      result.add((label: label, key: 'region'));
    }
    for (final year in years) {
      result.add((label: '$year 年', key: 'year_$year'));
    }
    return result;
  }
}
