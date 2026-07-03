import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/remote/childcare_remote_datasource.dart';
import '../data/repositories/childcare_repository_impl.dart';
import '../domain/entities/childcare.dart';
import '../domain/entities/childcare_penalty.dart';
import '../domain/repositories/childcare_repository.dart';
import 'preschool_providers.dart';

// ── 基礎依賴 ──────────────────────────────────────────────

final childcareRemoteProvider = Provider<ChildcareRemoteDataSource>(
  (ref) => ChildcareRemoteDataSource(ref.watch(dioClientProvider)),
);

final childcareRepoProvider = Provider<IChildcareRepository>(
  (ref) => ChildcareRepositoryImpl(ref.watch(childcareRemoteProvider)),
);

// ── 搜尋狀態 ──────────────────────────────────────────────

class ChildcareSearchFilter {
  final String keyword;
  final String city;
  final String district;
  final List<String> types; // 公設民營 / 社區公共托育家園 / 私立
  final bool hasVacancy; // 只看有空缺
  final List<String> evaluations; // 評鑑等級複選
  final bool quasiPublicOnly; // 只看準公共
  final int page;

  const ChildcareSearchFilter({
    this.keyword = '',
    this.city = '',
    this.district = '',
    this.types = const [],
    this.hasVacancy = false,
    this.evaluations = const [],
    this.quasiPublicOnly = false,
    this.page = 0,
  });

  ChildcareSearchFilter copyWith({
    String? keyword,
    String? city,
    String? district,
    List<String>? types,
    bool? hasVacancy,
    List<String>? evaluations,
    bool? quasiPublicOnly,
    int? page,
  }) {
    return ChildcareSearchFilter(
      keyword: keyword ?? this.keyword,
      city: city ?? this.city,
      district: district ?? this.district,
      types: types ?? this.types,
      hasVacancy: hasVacancy ?? this.hasVacancy,
      evaluations: evaluations ?? this.evaluations,
      quasiPublicOnly: quasiPublicOnly ?? this.quasiPublicOnly,
      page: page ?? this.page,
    );
  }

  int get activeFilterCount =>
      (city.isNotEmpty ? 1 : 0) +
      (district.isNotEmpty ? 1 : 0) +
      types.length +
      evaluations.length +
      (hasVacancy ? 1 : 0) +
      (quasiPublicOnly ? 1 : 0);
}

class ChildcareSearchNotifier extends StateNotifier<ChildcareSearchFilter> {
  ChildcareSearchNotifier() : super(const ChildcareSearchFilter());

  void setKeyword(String v) => state = state.copyWith(keyword: v, page: 0);
  void setCity(String v) => state = state.copyWith(city: v, district: '', page: 0);
  void setDistrict(String v) => state = state.copyWith(district: v, page: 0);
  void toggleVacancy() => state = state.copyWith(hasVacancy: !state.hasVacancy, page: 0);
  void toggleQuasiPublic() =>
      state = state.copyWith(quasiPublicOnly: !state.quasiPublicOnly, page: 0);
  void nextPage() => state = state.copyWith(page: state.page + 1);
  void reset() => state = const ChildcareSearchFilter();

  void toggleType(String type) {
    final updated = List<String>.from(state.types);
    updated.contains(type) ? updated.remove(type) : updated.add(type);
    state = state.copyWith(types: updated, page: 0);
  }

  void toggleEvaluation(String level) {
    final updated = List<String>.from(state.evaluations);
    updated.contains(level) ? updated.remove(level) : updated.add(level);
    state = state.copyWith(evaluations: updated, page: 0);
  }

  void applyFilter({
    required String city,
    required String district,
    required List<String> types,
    required bool hasVacancy,
    required List<String> evaluations,
    required bool quasiPublicOnly,
  }) {
    state = state.copyWith(
      city: city,
      district: district,
      types: types,
      hasVacancy: hasVacancy,
      evaluations: evaluations,
      quasiPublicOnly: quasiPublicOnly,
      page: 0,
    );
  }
}

final childcareSearchNotifierProvider =
    StateNotifierProvider<ChildcareSearchNotifier, ChildcareSearchFilter>(
  (ref) => ChildcareSearchNotifier(),
);

final childcareSearchResultsProvider =
    FutureProvider.autoDispose<List<Childcare>>((ref) async {
  final filter = ref.watch(childcareSearchNotifierProvider);
  final repo = ref.watch(childcareRepoProvider);
  return repo.search(
    keyword: filter.keyword.isEmpty ? null : filter.keyword,
    city: filter.city.isEmpty ? null : filter.city,
    district: filter.district.isEmpty ? null : filter.district,
    types: filter.types,
    hasVacancy: filter.hasVacancy ? true : null,
    evaluations: filter.evaluations,
    quasiPublicOnly: filter.quasiPublicOnly ? true : null,
    page: filter.page,
  );
});

// ── 詳情 ──────────────────────────────────────────────────

final childcareDetailProvider =
    FutureProvider.autoDispose.family<Childcare?, String>((ref, id) async {
  final repo = ref.watch(childcareRepoProvider);
  return repo.getById(id);
});

// ── 地圖 ──────────────────────────────────────────────────

final mapChildcaresProvider = FutureProvider<List<Childcare>>((ref) async {
  final repo = ref.watch(childcareRepoProvider);
  return repo.getAllForMap();
});

// ── 裁罰 ──────────────────────────────────────────────────

// 首頁：最新托嬰裁罰 feed
final latestChildcarePenaltiesProvider =
    FutureProvider<List<ChildcarePenalty>>((ref) async {
  final repo = ref.watch(childcareRepoProvider);
  return repo.getLatestPenalties(limit: 20);
});

// 裁罰專區：分頁頁碼
final childcarePenaltyListPageProvider = StateProvider<int>((ref) => 0);

// 裁罰專區：當前頁資料（由頁面累積）
final childcarePenaltyListProvider =
    FutureProvider.autoDispose<List<ChildcarePenalty>>((ref) async {
  final page = ref.watch(childcarePenaltyListPageProvider);
  final repo = ref.watch(childcareRepoProvider);
  return repo.getLatestPenalties(limit: 20, offset: page * 20);
});

// 中心詳情頁：該中心裁罰紀錄
final childcarePenaltiesByCenterProvider = FutureProvider.autoDispose
    .family<List<ChildcarePenalty>, String>((ref, centerId) async {
  final repo = ref.watch(childcareRepoProvider);
  return repo.getPenaltiesByCenterId(centerId);
});
