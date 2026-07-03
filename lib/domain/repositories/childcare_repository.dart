import '../entities/childcare.dart';

abstract class IChildcareRepository {
  Future<List<Childcare>> search({
    String? keyword,
    String? city,
    String? district,
    List<String> types = const [],
    bool? hasVacancy,
    List<String> evaluations = const [],
    bool? quasiPublicOnly,
    int page = 0,
    int pageSize = 20,
  });

  Future<Childcare?> getById(String id);

  Future<List<Childcare>> getAllForMap();
}
