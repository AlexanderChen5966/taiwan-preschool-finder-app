import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/remote/fee_remote_datasource.dart';
import '../data/repositories/fee_repository_impl.dart';
import '../domain/entities/fee.dart';
import '../domain/repositories/fee_repository.dart';
import 'preschool_providers.dart';

final feeRemoteProvider = Provider<FeeRemoteDataSource>(
  (ref) => FeeRemoteDataSource(ref.watch(dioClientProvider)),
);

final feeRepoProvider = Provider<IFeeRepository>(
  (ref) => FeeRepositoryImpl(ref.watch(feeRemoteProvider)),
);

final feesByPreschoolProvider =
    FutureProvider.autoDispose.family<List<Fee>, String>((ref, preschoolId) async {
  final repo = ref.watch(feeRepoProvider);
  return repo.getByPreschoolId(preschoolId);
});
