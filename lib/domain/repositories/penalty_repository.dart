import '../entities/penalty.dart';

abstract class IPenaltyRepository {
  Future<List<Penalty>> getByPreschoolId(String preschoolId);
  Future<List<Penalty>> getLatest({
    int limit = 20,
    int offset = 0,
    String city = '',
    List<String> districts = const [],
    List<int> years = const [],
  });
}
