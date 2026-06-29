import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/remote/penalty_remote_datasource.dart';
import '../data/repositories/penalty_repository_impl.dart';
import '../domain/entities/penalty.dart';
import '../domain/repositories/penalty_repository.dart';
import '../presentation/penalties/penalty_filter.dart';
import 'preschool_providers.dart';

final penaltyRemoteProvider = Provider<PenaltyRemoteDataSource>(
  (ref) => PenaltyRemoteDataSource(ref.watch(dioClientProvider)),
);

final penaltyRepoProvider = Provider<IPenaltyRepository>(
  (ref) => PenaltyRepositoryImpl(ref.watch(penaltyRemoteProvider)),
);

// 首頁：最新裁罰 feed（固定 20 筆）
final latestPenaltiesProvider = FutureProvider<List<Penalty>>((ref) async {
  final repo = ref.watch(penaltyRepoProvider);
  return repo.getLatest(limit: 20);
});

// 裁罰專區：分頁頁碼
final penaltyListPageProvider = StateProvider<int>((ref) => 0);

// 裁罰專區：篩選條件
final penaltyFilterProvider =
    StateProvider<PenaltyFilter>((ref) => const PenaltyFilter());

// 裁罰專區：當前頁資料（由 ConsumerStatefulWidget 累積）
final penaltyListProvider = FutureProvider.autoDispose<List<Penalty>>((ref) async {
  final page = ref.watch(penaltyListPageProvider);
  final filter = ref.watch(penaltyFilterProvider);
  final repo = ref.watch(penaltyRepoProvider);
  return repo.getLatest(
    limit: 20,
    offset: page * 20,
    city: filter.city,
    districts: filter.districts,
    years: filter.years,
  );
});

// 園所詳情頁：該園所裁罰紀錄
final preschoolPenaltiesProvider =
    FutureProvider.autoDispose.family<List<Penalty>, String>((ref, preschoolId) async {
  final repo = ref.watch(penaltyRepoProvider);
  return repo.getByPreschoolId(preschoolId);
});
