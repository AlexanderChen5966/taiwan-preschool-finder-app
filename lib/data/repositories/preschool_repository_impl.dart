import '../../domain/entities/preschool.dart';
import '../../domain/repositories/preschool_repository.dart';
import '../datasources/local/preschool_local_datasource.dart';
import '../datasources/remote/preschool_remote_datasource.dart';

class PreschoolRepositoryImpl implements IPreschoolRepository {
  final PreschoolRemoteDataSource _remote;
  final PreschoolLocalDataSource _local;

  PreschoolRepositoryImpl(this._remote, this._local);

  @override
  Future<List<Preschool>> search({
    String? keyword,
    String? city,
    String? district,
    List<String> types = const [],
    bool? hasPenalty,
    int page = 0,
    int pageSize = 20,
  }) {
    return _remote.search(
      keyword: keyword,
      city: city,
      district: district,
      types: types,
      hasPenalty: hasPenalty,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<Preschool?> getById(String id) async {
    // 網路優先：有網路時一律抓最新資料並更新快取
    try {
      final remote = await _remote.getById(id);
      if (remote != null) {
        _local.cache(remote);
        return remote;
      }
    } catch (_) {
      // 網路錯誤 → 落回本地快取（離線瀏覽）
    }
    return _local.get(id);
  }

  @override
  Future<List<Preschool>> getAllForMap() => _remote.getAllForMap();

  @override
  Future<List<String>> getCities() => _remote.getCities();
}
