import '../../domain/entities/childcare.dart';
import '../../domain/entities/childcare_penalty.dart';
import '../../domain/repositories/childcare_repository.dart';
import '../datasources/remote/childcare_remote_datasource.dart';

class ChildcareRepositoryImpl implements IChildcareRepository {
  final ChildcareRemoteDataSource _remote;

  ChildcareRepositoryImpl(this._remote);

  @override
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
  }) {
    return _remote.search(
      keyword: keyword,
      city: city,
      district: district,
      types: types,
      hasVacancy: hasVacancy,
      evaluations: evaluations,
      quasiPublicOnly: quasiPublicOnly,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<Childcare?> getById(String id) => _remote.getById(id);

  @override
  Future<List<Childcare>> getAllForMap() => _remote.getAllForMap();

  @override
  Future<List<ChildcarePenalty>> getLatestPenalties({
    int limit = 20,
    int offset = 0,
  }) =>
      _remote.getLatestPenalties(limit: limit, offset: offset);

  @override
  Future<List<ChildcarePenalty>> getPenaltiesByCenterId(String id) =>
      _remote.getPenaltiesByCenterId(id);
}
