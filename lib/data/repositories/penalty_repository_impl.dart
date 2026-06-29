import '../../domain/entities/penalty.dart';
import '../../domain/repositories/penalty_repository.dart';
import '../datasources/remote/penalty_remote_datasource.dart';

class PenaltyRepositoryImpl implements IPenaltyRepository {
  final PenaltyRemoteDataSource _remote;

  PenaltyRepositoryImpl(this._remote);

  @override
  Future<List<Penalty>> getByPreschoolId(String preschoolId) =>
      _remote.getByPreschoolId(preschoolId);

  @override
  Future<List<Penalty>> getLatest({
    int limit = 20,
    int offset = 0,
    String city = '',
    List<String> districts = const [],
    List<int> years = const [],
  }) =>
      _remote.getLatest(
        limit: limit,
        offset: offset,
        city: city,
        districts: districts,
        years: years,
      );
}
