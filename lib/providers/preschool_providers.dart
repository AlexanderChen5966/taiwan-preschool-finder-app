import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/local/preschool_local_datasource.dart';
import '../data/datasources/remote/dio_client.dart';
import '../data/datasources/remote/preschool_remote_datasource.dart';
import '../data/repositories/preschool_repository_impl.dart';
import '../domain/entities/preschool.dart';
import '../domain/repositories/preschool_repository.dart';

// ── 基礎依賴 ──────────────────────────────────────────────

final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final preschoolRemoteProvider = Provider<PreschoolRemoteDataSource>(
  (ref) => PreschoolRemoteDataSource(ref.watch(dioClientProvider)),
);

final preschoolLocalProvider = Provider<PreschoolLocalDataSource>(
  (ref) => PreschoolLocalDataSource(),
);

final preschoolRepoProvider = Provider<IPreschoolRepository>(
  (ref) => PreschoolRepositoryImpl(
    ref.watch(preschoolRemoteProvider),
    ref.watch(preschoolLocalProvider),
  ),
);

// ── 搜尋狀態 ──────────────────────────────────────────────

class SearchFilter {
  final String keyword;
  final String city;
  final String district;
  final List<String> types;
  final bool hasPenalty;
  final int page;

  const SearchFilter({
    this.keyword = '',
    this.city = '',
    this.district = '',
    this.types = const [],
    this.hasPenalty = false,
    this.page = 0,
  });

  SearchFilter copyWith({
    String? keyword,
    String? city,
    String? district,
    List<String>? types,
    bool? hasPenalty,
    int? page,
  }) {
    return SearchFilter(
      keyword: keyword ?? this.keyword,
      city: city ?? this.city,
      district: district ?? this.district,
      types: types ?? this.types,
      hasPenalty: hasPenalty ?? this.hasPenalty,
      page: page ?? this.page,
    );
  }

  bool get isEmpty => keyword.isEmpty && city.isEmpty && types.isEmpty && !hasPenalty;

  int get activeFilterCount =>
      (city.isNotEmpty ? 1 : 0) +
      (district.isNotEmpty ? 1 : 0) +
      types.length +
      (hasPenalty ? 1 : 0);
}

class SearchNotifier extends StateNotifier<SearchFilter> {
  SearchNotifier() : super(const SearchFilter());

  void setKeyword(String v) => state = state.copyWith(keyword: v, page: 0);
  void setCity(String v) => state = state.copyWith(city: v, district: '', page: 0);
  void setDistrict(String v) => state = state.copyWith(district: v, page: 0);
  void togglePenalty() => state = state.copyWith(hasPenalty: !state.hasPenalty, page: 0);
  void nextPage() => state = state.copyWith(page: state.page + 1);
  void reset() => state = const SearchFilter();

  void toggleType(String type) {
    final updated = List<String>.from(state.types);
    if (updated.contains(type)) {
      updated.remove(type);
    } else {
      updated.add(type);
    }
    state = state.copyWith(types: updated, page: 0);
  }

  void applyFilter({
    required String city,
    required String district,
    required List<String> types,
    required bool penaltyOnly,
  }) {
    state = state.copyWith(
      city: city,
      district: district,
      types: types,
      hasPenalty: penaltyOnly,
      page: 0,
    );
  }
}

final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, SearchFilter>(
  (ref) => SearchNotifier(),
);

final searchResultsProvider = FutureProvider.autoDispose<List<Preschool>>((ref) async {
  final filter = ref.watch(searchNotifierProvider);
  final repo = ref.watch(preschoolRepoProvider);
  return repo.search(
    keyword: filter.keyword.isEmpty ? null : filter.keyword,
    city: filter.city.isEmpty ? null : filter.city,
    district: filter.district.isEmpty ? null : filter.district,
    types: filter.types,
    hasPenalty: filter.hasPenalty ? true : null,
    page: filter.page,
  );
});

// ── 詳情 ──────────────────────────────────────────────────

final preschoolDetailProvider =
    FutureProvider.autoDispose.family<Preschool?, String>((ref, id) async {
  final repo = ref.watch(preschoolRepoProvider);
  return repo.getById(id);
});

// ── 地圖 ──────────────────────────────────────────────────

final mapPreschoolsProvider = FutureProvider<List<Preschool>>((ref) async {
  final repo = ref.watch(preschoolRepoProvider);
  return repo.getAllForMap();
});

// ── 縣市列表 ──────────────────────────────────────────────

final citiesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(preschoolRepoProvider);
  return repo.getCities();
});
