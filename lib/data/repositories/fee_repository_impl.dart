import '../../domain/entities/fee.dart';
import '../../domain/repositories/fee_repository.dart';
import '../datasources/remote/fee_remote_datasource.dart';

class FeeRepositoryImpl implements IFeeRepository {
  final FeeRemoteDataSource _remote;

  FeeRepositoryImpl(this._remote);

  @override
  Future<List<Fee>> getByPreschoolId(String preschoolId) =>
      _remote.getByPreschoolId(preschoolId);
}
