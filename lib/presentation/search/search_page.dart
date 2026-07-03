import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/childcare.dart';
import '../../domain/entities/preschool.dart';
import '../../providers/app_mode_provider.dart';
import '../../providers/childcare_providers.dart';
import '../../providers/preschool_providers.dart';
import '../widgets/childcare_card.dart';
import '../widgets/preschool_card.dart';
import '../widgets/svg_icon.dart';
import 'childcare_filter_bottom_sheet.dart';
import 'filter_bottom_sheet.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();
  Timer? _debounce;

  // 累積分頁結果（依模式分開累積）
  List<Preschool> _accumulated = [];
  List<Childcare> _accumulatedCc = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // 托嬰中心評鑑等級選項
  static const _ccEvaluations = ['優等', '甲等'];

  bool get _isChildcare => ref.read(appModeProvider) == AppMode.childcare;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (maxScroll > 0 && current >= maxScroll - 300 && !_isLoadingMore && _hasMore) {
      _loadMore();
    }
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) return;
    if (_isChildcare) {
      if (ref.read(childcareSearchResultsProvider).isLoading) return;
      setState(() => _isLoadingMore = true);
      ref.read(childcareSearchNotifierProvider.notifier).nextPage();
    } else {
      if (ref.read(searchResultsProvider).isLoading) return;
      setState(() => _isLoadingMore = true);
      ref.read(searchNotifierProvider.notifier).nextPage();
    }
  }

  void _onKeywordChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (_isChildcare) {
        ref.read(childcareSearchNotifierProvider.notifier).setKeyword(v);
      } else {
        ref.read(searchNotifierProvider.notifier).setKeyword(v);
      }
    });
  }

  void _clearSearch() {
    _controller.clear();
    if (_isChildcare) {
      ref.read(childcareSearchNotifierProvider.notifier).setKeyword('');
    } else {
      ref.read(searchNotifierProvider.notifier).setKeyword('');
    }
  }

  Future<void> _openFilter() async {
    final filter = ref.read(searchNotifierProvider);
    final result = await FilterBottomSheet.show(
      context,
      city: filter.city,
      district: filter.district,
      types: filter.types,
      penaltyOnly: filter.hasPenalty,
    );
    if (result != null) {
      ref.read(searchNotifierProvider.notifier).applyFilter(
            city: result.city,
            district: result.district,
            types: result.types,
            penaltyOnly: result.penaltyOnly,
          );
    }
  }

  Future<void> _openChildcareFilter() async {
    final filter = ref.read(childcareSearchNotifierProvider);
    final result = await ChildcareFilterBottomSheet.show(
      context,
      city: filter.city,
      district: filter.district,
      types: filter.types,
      hasVacancy: filter.hasVacancy,
      evaluations: filter.evaluations,
      quasiPublicOnly: filter.quasiPublicOnly,
    );
    if (result != null) {
      ref.read(childcareSearchNotifierProvider.notifier).applyFilter(
            city: result.city,
            district: result.district,
            types: result.types,
            hasVacancy: result.hasVacancy,
            evaluations: result.evaluations,
            quasiPublicOnly: result.quasiPublicOnly,
          );
    }
  }

  void _resetAccumulation() {
    if (!mounted) {
      return;
    }
    setState(() {
      _accumulated = [];
      _accumulatedCc = [];
      _hasMore = true;
      _isLoadingMore = false;
    });
  }

  // 判斷篩選條件（非 page）是否變化
  bool _criteriaChanged(SearchFilter prev, SearchFilter next) {
    if (prev.keyword != next.keyword) return true;
    if (prev.city != next.city) return true;
    if (prev.district != next.district) return true;
    if (prev.hasPenalty != next.hasPenalty) return true;
    if (prev.types.length != next.types.length) return true;
    for (int i = 0; i < prev.types.length; i++) {
      if (prev.types[i] != next.types[i]) return true;
    }
    return false;
  }

  bool _ccCriteriaChanged(ChildcareSearchFilter prev, ChildcareSearchFilter next) {
    if (prev.keyword != next.keyword) return true;
    if (prev.city != next.city) return true;
    if (prev.district != next.district) return true;
    if (prev.hasVacancy != next.hasVacancy) return true;
    if (prev.quasiPublicOnly != next.quasiPublicOnly) return true;
    if (prev.types.join(',') != next.types.join(',')) return true;
    if (prev.evaluations.join(',') != next.evaluations.join(',')) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(appModeProvider);
    final isChildcare = mode == AppMode.childcare;

    // 模式切換時清空累積結果與關鍵字
    ref.listen<AppMode>(appModeProvider, (prev, next) {
      if (prev == next) return;
      _controller.clear();
      _resetAccumulation();
    });

    // 篩選條件變化時清空累積結果
    ref.listen<SearchFilter>(searchNotifierProvider, (prev, next) {
      if (prev == null || !_criteriaChanged(prev, next)) return;
      _resetAccumulation();
    });
    ref.listen<ChildcareSearchFilter>(childcareSearchNotifierProvider,
        (prev, next) {
      if (prev == null || !_ccCriteriaChanged(prev, next)) return;
      _resetAccumulation();
    });

    // 每頁結果到達時累積
    ref.listen<AsyncValue<List<Preschool>>>(searchResultsProvider, (_, next) {
      next.whenData((data) {
        final page = ref.read(searchNotifierProvider).page;
        if (!mounted) { return; }
        setState(() {
          _accumulated = page == 0 ? data : [..._accumulated, ...data];
          _hasMore = data.length >= 20;
          _isLoadingMore = false;
        });
      });
      if (next.hasError && mounted) {
        setState(() => _isLoadingMore = false);
      }
    });
    ref.listen<AsyncValue<List<Childcare>>>(childcareSearchResultsProvider,
        (_, next) {
      next.whenData((data) {
        final page = ref.read(childcareSearchNotifierProvider).page;
        if (!mounted) { return; }
        setState(() {
          _accumulatedCc = page == 0 ? data : [..._accumulatedCc, ...data];
          _hasMore = data.length >= 20;
          _isLoadingMore = false;
        });
      });
      if (next.hasError && mounted) {
        setState(() => _isLoadingMore = false);
      }
    });

    final activeFilterCount = isChildcare
        ? ref.watch(childcareSearchNotifierProvider).activeFilterCount
        : ref.watch(searchNotifierProvider).activeFilterCount;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildSearchHeader(activeFilterCount, isChildcare),
            isChildcare ? _buildChildcareChipsRow() : _buildPreschoolChipsRow(),
            _buildResultsBar(isChildcare),
            Expanded(
              child: isChildcare
                  ? _buildChildcareResults(
                      ref.watch(childcareSearchResultsProvider))
                  : _buildResults(ref.watch(searchResultsProvider)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader(int activeCount, bool isChildcare) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: SvgIcon(
                'assets/icons/ui/back-arrow.svg',
                size: 24,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _buildSearchInput(isChildcare)),
          const SizedBox(width: 8),
          _FilterButton(
            count: activeCount,
            onTap: isChildcare ? _openChildcareFilter : _openFilter,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchInput(bool isChildcare) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SvgIcon('assets/icons/tab/search.svg', size: 16, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: _onKeywordChanged,
              style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                filled: false,
                hintText: isChildcare ? '搜尋托嬰中心名稱' : '搜尋園所名稱或地址',
                hintStyle: TextStyle(
                  fontSize: 15,
                  color: AppTheme.textSecondary.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => value.text.isNotEmpty
                ? GestureDetector(
                    onTap: _clearSearch,
                    child: SvgIcon(
                      'assets/icons/ui/close.svg',
                      size: 16,
                      color: AppTheme.textSecondary,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildPreschoolChipsRow() {
    final filter = ref.watch(searchNotifierProvider);
    final chips = <Widget>[
      // 全部類型：清除 type/penalty 篩選，保留 city
      _Chip(
        label: '全部類型',
        leadingIcon: 'assets/icons/ui/filter.svg',
        isActive: filter.types.isEmpty && !filter.hasPenalty,
        onTap: () {
          final f = ref.read(searchNotifierProvider);
          ref.read(searchNotifierProvider.notifier).applyFilter(
                city: f.city,
                district: f.district,
                types: const <String>[],
                penaltyOnly: false,
              );
        },
      ),
      // 縣市 chip（有選縣市才顯示）
      if (filter.city.isNotEmpty)
        _Chip(
          label: filter.city,
          leadingIcon: 'assets/icons/ui/location-pin.svg',
          isActive: true,
          onTap: () => ref.read(searchNotifierProvider.notifier).setCity(''),
        ),
      _Chip(
        label: '有裁罰紀錄',
        isActive: filter.hasPenalty,
        onTap: () => ref.read(searchNotifierProvider.notifier).togglePenalty(),
      ),
      ...['公立', '非營利', '準公共', '私立'].map(
        (type) => _Chip(
          label: type,
          isActive: filter.types.contains(type),
          onTap: () => ref.read(searchNotifierProvider.notifier).toggleType(type),
        ),
      ),
    ];
    return _chipsContainer(chips);
  }

  Widget _buildChildcareChipsRow() {
    final filter = ref.watch(childcareSearchNotifierProvider);
    final notifier = ref.read(childcareSearchNotifierProvider.notifier);
    final chips = <Widget>[
      _Chip(
        label: '全部類型',
        leadingIcon: 'assets/icons/ui/filter.svg',
        isActive: filter.types.isEmpty &&
            !filter.hasVacancy &&
            !filter.quasiPublicOnly &&
            filter.evaluations.isEmpty,
        onTap: notifier.reset,
      ),
      // 縣市 chip（有選縣市才顯示，點擊清除）
      if (filter.city.isNotEmpty)
        _Chip(
          label: filter.district.isNotEmpty
              ? '${filter.city}${filter.district}'
              : filter.city,
          leadingIcon: 'assets/icons/ui/location-pin.svg',
          isActive: true,
          onTap: () => notifier.setCity(''),
        ),
      _Chip(
        label: '只看有空缺',
        isActive: filter.hasVacancy,
        onTap: notifier.toggleVacancy,
      ),
      ...[('公設民營', '公設民營'), ('社區公托', '社區公共托育家園'), ('私立', '私立')].map(
        (t) => _Chip(
          label: t.$1,
          isActive: filter.types.contains(t.$2),
          onTap: () => notifier.toggleType(t.$2),
        ),
      ),
      _Chip(
        label: '準公共',
        isActive: filter.quasiPublicOnly,
        onTap: notifier.toggleQuasiPublic,
      ),
      ..._ccEvaluations.map(
        (level) => _Chip(
          label: '評鑑$level',
          isActive: filter.evaluations.contains(level),
          onTap: () => notifier.toggleEvaluation(level),
        ),
      ),
    ];
    return _chipsContainer(chips);
  }

  Widget _chipsContainer(List<Widget> chips) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            for (int i = 0; i < chips.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              chips[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsBar(bool isChildcare) {
    final count = isChildcare ? _accumulatedCc.length : _accumulated.length;
    if (count == 0) return const SizedBox.shrink();
    final unit = isChildcare ? '間托嬰中心' : '間園所';
    final label = _hasMore ? '共 $count+ $unit' : '共 $count $unit';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      color: AppTheme.background,
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _buildResults(AsyncValue<List<Preschool>> resultsAsync) {
    // 初始載入中
    if (resultsAsync.isLoading && _accumulated.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    // 載入失敗
    if (resultsAsync.hasError && _accumulated.isEmpty) {
      return Center(
        child: Text(
          '載入失敗：${resultsAsync.error}',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }
    // 無結果
    if (_accumulated.isEmpty) {
      return const Center(
        child: Text(
          '找不到符合的幼兒園',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
        ),
      );
    }
    // 結果列表（含底部 loading 指示）
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: _accumulated.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _accumulated.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return PreschoolCard(preschool: _accumulated[i]);
      },
    );
  }

  Widget _buildChildcareResults(AsyncValue<List<Childcare>> resultsAsync) {
    if (resultsAsync.isLoading && _accumulatedCc.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (resultsAsync.hasError && _accumulatedCc.isEmpty) {
      return Center(
        child: Text(
          '載入失敗：${resultsAsync.error}',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }
    if (_accumulatedCc.isEmpty) {
      return const Center(
        child: Text(
          '找不到符合的托嬰中心',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
        ),
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: _accumulatedCc.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _accumulatedCc.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return ChildcareCard(childcare: _accumulatedCc[i]);
      },
    );
  }
}

class _FilterButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _FilterButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = count > 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryBg : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.border,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon(
              'assets/icons/ui/filter.svg',
              size: 14,
              color: isActive ? AppTheme.primary : AppTheme.textPrimary,
            ),
            const SizedBox(width: 5),
            Text(
              '篩選',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive ? AppTheme.primary : AppTheme.textPrimary,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 5),
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String? leadingIcon;
  final bool isActive;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    this.leadingIcon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryBg : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.border,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              SvgIcon(
                leadingIcon!,
                size: 13,
                color: isActive ? AppTheme.primary : AppTheme.textSecondary,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
                color: isActive ? AppTheme.primary : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
