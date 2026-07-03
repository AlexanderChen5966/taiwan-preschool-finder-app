import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/childcare_penalty.dart';
import '../../domain/entities/penalty.dart';
import '../../providers/app_mode_provider.dart';
import '../../providers/childcare_providers.dart';
import '../../providers/penalty_providers.dart';
import '../widgets/childcare_penalty_card.dart';
import '../widgets/svg_icon.dart';
import 'penalty_filter.dart';
import 'penalty_filter_bottom_sheet.dart';

class PenaltyListPage extends ConsumerStatefulWidget {
  const PenaltyListPage({super.key});

  @override
  ConsumerState<PenaltyListPage> createState() => _PenaltyListPageState();
}

class _PenaltyListPageState extends ConsumerState<PenaltyListPage> {
  final _scrollController = ScrollController();

  List<Penalty> _accumulated = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;
  PenaltyFilter _filter = const PenaltyFilter();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) { return; }
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (maxScroll > 0 && current >= maxScroll - 300 && !_isLoadingMore && _hasMore) {
      _loadMore();
    }
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) { return; }
    if (ref.read(penaltyListProvider).isLoading) { return; }
    setState(() => _isLoadingMore = true);
    ref.read(penaltyListPageProvider.notifier).state++;
  }

  Future<void> _refresh() async {
    setState(() {
      _accumulated = [];
      _hasMore = true;
      _isLoadingMore = false;
    });
    ref.read(penaltyListPageProvider.notifier).state = 0;
    ref.invalidate(penaltyListProvider);
  }

  Future<void> _openFilter() async {
    final result = await PenaltyFilterBottomSheet.show(context, _filter);
    if (result != null) {
      if (!mounted) { return; }
      ref.read(penaltyListPageProvider.notifier).state = 0;
      ref.read(penaltyFilterProvider.notifier).state = result;
      setState(() {
        _filter = result;
        _accumulated = [];
        _hasMore = true;
        _isLoadingMore = false;
      });
    }
  }

  void _removeFilter(String key) {
    PenaltyFilter updated = _filter;
    if (key == 'region') {
      updated = _filter.copyWith(city: '', districts: []);
    } else if (key.startsWith('year_')) {
      final year = int.parse(key.substring(5));
      updated = _filter.copyWith(
        years: _filter.years.where((y) => y != year).toList(),
      );
    }
    ref.read(penaltyListPageProvider.notifier).state = 0;
    ref.read(penaltyFilterProvider.notifier).state = updated;
    setState(() {
      _filter = updated;
      _accumulated = [];
      _hasMore = true;
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<Penalty>>>(penaltyListProvider, (_, next) {
      next.whenData((data) {
        final page = ref.read(penaltyListPageProvider);
        if (!mounted) { return; }
        setState(() {
          _accumulated = page == 0 ? data : [..._accumulated, ...data];
          _hasMore = data.length >= 20;
          _isLoadingMore = false;
        });
      });
      if (next.hasError && mounted) setState(() => _isLoadingMore = false);
    });

    final penaltiesAsync = ref.watch(penaltyListProvider);
    final isChildcare = ref.watch(appModeProvider) == AppMode.childcare;

    return Scaffold(
      backgroundColor: AppTheme.penaltyListBackground,
      body: SafeArea(
        bottom: false,
        child: isChildcare
            ? const _ChildcarePenaltyFeed()
            : Column(
                children: [
                  _PenaltyHeader(filter: _filter, onFilter: _openFilter),
                  if (!_filter.isEmpty) _ActiveFilterChipsRow(
                    filter: _filter,
                    onRemove: _removeFilter,
                  ),
                  if (_accumulated.isNotEmpty) _StatsBar(list: _accumulated),
                  Expanded(child: _buildBody(penaltiesAsync)),
                ],
              ),
      ),
    );
  }

  Widget _buildBody(AsyncValue<List<Penalty>> penaltiesAsync) {
    if (penaltiesAsync.isLoading && _accumulated.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (penaltiesAsync.hasError && _accumulated.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('無法載入資料'),
            TextButton(
              onPressed: _refresh,
              child: const Text('重試'),
            ),
          ],
        ),
      );
    }
    if (_accumulated.isEmpty) {
      return const Center(
        child: Text('目前無裁罰紀錄',
            style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    final groups = _groupByMonth(_accumulated);
    final items = <Widget>[];
    groups.forEach((month, penalties) {
      items.add(_DateDivider(label: month));
      for (final p in penalties) {
        items.add(_PenaltyRecordCard(penalty: p));
      }
    });
    if (_isLoadingMore) {
      items.add(const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ));
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppTheme.penaltyRed,
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: items,
      ),
    );
  }

  static Map<String, List<Penalty>> _groupByMonth(List<Penalty> list) {
    final map = <String, List<Penalty>>{};
    for (final p in list) {
      final parts = p.penaltyDate.split('-');
      final key = parts.length >= 2
          ? '${parts[0]} 年 ${int.tryParse(parts[1]) ?? parts[1]} 月'
          : '日期不詳';
      map.putIfAbsent(key, () => []).add(p);
    }
    return map;
  }
}

// ── 標題列 ────────────────────────────────────────────────

// 托嬰中心模式：裁罰 feed（crc 兒少法裁罰，含未比對到名冊的案件）
class _ChildcarePenaltyFeed extends ConsumerStatefulWidget {
  const _ChildcarePenaltyFeed();

  @override
  ConsumerState<_ChildcarePenaltyFeed> createState() =>
      _ChildcarePenaltyFeedState();
}

class _ChildcarePenaltyFeedState extends ConsumerState<_ChildcarePenaltyFeed> {
  final _scrollController = ScrollController();

  List<ChildcarePenalty> _accumulated = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) { return; }
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (maxScroll > 0 && current >= maxScroll - 300 && !_isLoadingMore && _hasMore) {
      if (ref.read(childcarePenaltyListProvider).isLoading) { return; }
      setState(() => _isLoadingMore = true);
      ref.read(childcarePenaltyListPageProvider.notifier).state++;
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _accumulated = [];
      _hasMore = true;
      _isLoadingMore = false;
    });
    ref.read(childcarePenaltyListPageProvider.notifier).state = 0;
    ref.invalidate(childcarePenaltyListProvider);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<ChildcarePenalty>>>(childcarePenaltyListProvider,
        (_, next) {
      next.whenData((data) {
        final page = ref.read(childcarePenaltyListPageProvider);
        if (!mounted) { return; }
        setState(() {
          _accumulated = page == 0 ? data : [..._accumulated, ...data];
          _hasMore = data.length >= 20;
          _isLoadingMore = false;
        });
      });
      if (next.hasError && mounted) setState(() => _isLoadingMore = false);
    });

    final penaltiesAsync = ref.watch(childcarePenaltyListProvider);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppTheme.border)),
          ),
          child: const Text(
            '裁罰專區',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        // §107 揭露門檻警語（常駐）
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.semiPublicBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            '依《兒少權法》§107，托嬰中心僅「停辦」等級處分才會公開揭露，'
            '查無紀錄不代表安全，建議仍向地方社會局查證。',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppTheme.semiPublicText,
            ),
          ),
        ),
        Expanded(child: _buildFeedBody(penaltiesAsync)),
      ],
    );
  }

  Widget _buildFeedBody(AsyncValue<List<ChildcarePenalty>> penaltiesAsync) {
    if (penaltiesAsync.isLoading && _accumulated.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (penaltiesAsync.hasError && _accumulated.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('無法載入資料'),
            TextButton(onPressed: _refresh, child: const Text('重試')),
          ],
        ),
      );
    }
    if (_accumulated.isEmpty) {
      return const Center(
        child: Text('目前無公開裁罰紀錄',
            style: TextStyle(color: AppTheme.textSecondary)),
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppTheme.primary,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: _accumulated.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          if (i == _accumulated.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          return ChildcarePenaltyCard(penalty: _accumulated[i]);
        },
      ),
    );
  }
}

class _PenaltyHeader extends StatelessWidget {
  final PenaltyFilter filter;
  final VoidCallback onFilter;

  const _PenaltyHeader({required this.filter, required this.onFilter});

  @override
  Widget build(BuildContext context) {
    final hasFilter = !filter.isEmpty;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          const Text(
            '裁罰紀錄',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onFilter,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: hasFilter ? AppTheme.primaryBg : AppTheme.inputBg,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: hasFilter ? AppTheme.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgIcon(
                        'assets/icons/ui/filter.svg',
                        size: 14,
                        color: hasFilter
                            ? AppTheme.primary
                            : AppTheme.textPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '篩選',
                        style: TextStyle(
                          fontSize: 13,
                          color: hasFilter
                              ? AppTheme.primary
                              : AppTheme.textPrimary,
                          fontWeight: hasFilter
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasFilter)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${filter.activeCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 已套用篩選 Chip 列 ─────────────────────────────────────

class _ActiveFilterChipsRow extends StatelessWidget {
  final PenaltyFilter filter;
  final void Function(String key) onRemove;

  const _ActiveFilterChipsRow(
      {required this.filter, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final labels = filter.activeLabels;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        children: labels
            .map((item) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ActiveFilterChip(
                    label: item.label,
                    bgColor: item.key == 'region'
                        ? AppTheme.penaltyLightBg
                        : AppTheme.nonprofitBg,
                    borderColor: item.key == 'region'
                        ? AppTheme.penaltyCardBorder
                        : AppTheme.nonprofitBorder,
                    textColor: item.key == 'region'
                        ? AppTheme.penaltyRed
                        : AppTheme.nonprofitText,
                    onRemove: () => onRemove(item.key),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onRemove;

  const _ActiveFilterChip({
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 0, 6, 0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: 14, color: textColor),
          ),
        ],
      ),
    );
  }
}

// ── 統計橫幅 ──────────────────────────────────────────────

class _StatsBar extends StatelessWidget {
  final List<Penalty> list;

  const _StatsBar({required this.list});

  @override
  Widget build(BuildContext context) {
    final schoolCount = list.map((p) => p.preschoolId).toSet().length;
    final cityCount = list
        .where((p) => p.preschoolCity?.isNotEmpty ?? false)
        .map((p) => p.preschoolCity!)
        .toSet()
        .length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.penaltyCardBg,
        border: Border(bottom: BorderSide(color: AppTheme.penaltyCardBorder)),
      ),
      child: Row(
        children: [
          _StatItem(value: _fmt(list.length), label: '載入筆數'),
          const SizedBox(width: 24),
          _StatItem(value: _fmt(schoolCount), label: '受罰園所'),
          const SizedBox(width: 24),
          _StatItem(value: '$cityCount', label: '縣市'),
        ],
      ),
    );
  }

  static String _fmt(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.penaltyRed)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }
}

// ── 月份分隔線 ────────────────────────────────────────────

class _DateDivider extends StatelessWidget {
  final String label;

  const _DateDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary)),
          const SizedBox(width: 6),
          const Expanded(child: Divider(height: 1, color: AppTheme.border)),
        ],
      ),
    );
  }
}

// ── 裁罰記錄卡片 ──────────────────────────────────────────

class _PenaltyRecordCard extends StatelessWidget {
  final Penalty penalty;

  const _PenaltyRecordCard({required this.penalty});

  @override
  Widget build(BuildContext context) {
    final schoolName = penalty.preschoolName ?? '（未知園所）';
    final location = [penalty.preschoolCity, penalty.preschoolDistrict]
        .where((s) => s?.isNotEmpty ?? false)
        .join(' ');
    final displayType = _displayPenaltyType(penalty);

    return GestureDetector(
      onTap: () => context.push(
        '/preschool/${penalty.preschoolId}',
        extra: <String, dynamic>{'name': schoolName},
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D2419).withValues(alpha: 0.07),
              blurRadius: 5,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 3.5, color: AppTheme.penaltyRed),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                schoolName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.penaltyLightBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                displayType,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.penaltyRed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (penalty.penaltyAmount != null) ...[
                              Text(
                                '${_fmt(penalty.penaltyAmount!)} 元',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.penaltyRed,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Text(
                              penalty.penaltyDate,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                        if (penalty.violationLaw?.isNotEmpty ?? false) ...[
                          const SizedBox(height: 5),
                          Text(
                            penalty.violationLaw!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              height: 1.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (location.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const SvgIcon(
                                'assets/icons/ui/location-pin.svg',
                                size: 10,
                                color: AppTheme.hintText,
                              ),
                              const SizedBox(width: 4),
                              Text(location,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.hintText)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _displayPenaltyType(Penalty penalty) {
    if (penalty.penaltyAmount != null) { return '罰鍰'; }
    final source = [
      penalty.description,
      penalty.penaltyType,
      penalty.violationLaw,
    ].whereType<String>().join(' ');
    for (final type in const ['減招', '停招', '廢止', '撤銷', '警告']) {
      if (source.contains(type)) { return type; }
    }
    return '裁罰';
  }

  static String _fmt(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
