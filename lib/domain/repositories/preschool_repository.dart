import '../entities/preschool.dart';

abstract class IPreschoolRepository {
  Future<List<Preschool>> search({
    String? keyword,
    String? city,
    String? district,
    List<String> types = const [],
    bool? hasPenalty,
    int page = 0,
    int pageSize = 20,
  });

  Future<Preschool?> getById(String id);

  Future<List<Preschool>> getAllForMap();

  Future<List<String>> getCities();
}
