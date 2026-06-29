import 'package:flutter/material.dart';
import '../../core/constants/city_districts.dart';
import '../../core/theme/app_theme.dart';
import 'penalty_filter.dart';

const _sectionLabelStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppTheme.labelText,
  letterSpacing: 0.3,
);

class PenaltyFilterBottomSheet extends StatefulWidget {
  final PenaltyFilter initialFilter;

  const PenaltyFilterBottomSheet({super.key, required this.initialFilter});

  static Future<PenaltyFilter?> show(
      BuildContext context, PenaltyFilter current) {
    return showModalBottomSheet<PenaltyFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          PenaltyFilterBottomSheet(initialFilter: current),
    );
  }

  @override
  State<PenaltyFilterBottomSheet> createState() =>
      _PenaltyFilterBottomSheetState();
}

class _PenaltyFilterBottomSheetState
    extends State<PenaltyFilterBottomSheet> {
  late PenaltyFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildHandle(),
            _buildHeader(),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  _buildRegionSection(),
                  _buildSectionDivider(),
                  _buildYearSection(),
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHandle() => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: AppTheme.toggleInactive,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 8, 12),
        child: Row(
          children: [
            const Text(
              '篩選條件',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppTheme.inputBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      );

  Widget _buildSectionDivider() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: Divider(height: 1, color: AppTheme.border),
      );

  Widget _buildRegionSection() {
    final cities = kCityDistricts.keys.toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('縣市', style: _sectionLabelStyle),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            childAspectRatio: 2.2,
            crossAxisSpacing: 7,
            mainAxisSpacing: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: cities.map((city) {
              final selected = _draft.city == city;
              return GestureDetector(
                onTap: () => setState(() {
                  _draft = _draft.copyWith(
                    city: selected ? '' : city,
                    districts: [],
                  );
                }),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primaryBg : AppTheme.inputBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          selected ? AppTheme.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    city,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? AppTheme.primary
                          : AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
          ),
          _buildDistrictSection(),
        ],
      ),
    );
  }

  Widget _buildDistrictSection() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: _draft.city.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                _buildSectionDivider(),
                const SizedBox(height: 14),
                const Text('行政區', style: _sectionLabelStyle),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children:
                      (kCityDistricts[_draft.city] ?? []).map((dist) {
                    final sel = _draft.districts.contains(dist);
                    return GestureDetector(
                      onTap: () => setState(() {
                        final list = List<String>.from(_draft.districts);
                        sel ? list.remove(dist) : list.add(dist);
                        _draft = _draft.copyWith(districts: list);
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppTheme.primaryBg
                              : AppTheme.inputBg,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: sel
                                ? AppTheme.primary
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          dist,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: sel
                                ? AppTheme.primary
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            )
          : const SizedBox(width: double.infinity),
    );
  }

  Widget _buildYearSection() {
    final currentYear = DateTime.now().year;
    final years = [currentYear, currentYear - 1, currentYear - 2];

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('年份（可多選）', style: _sectionLabelStyle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: years.map((year) {
              final selected = _draft.years.contains(year);
              return GestureDetector(
                onTap: () => setState(() {
                  final list = List<int>.from(_draft.years);
                  selected ? list.remove(year) : list.add(year);
                  _draft = _draft.copyWith(years: list);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primaryBg : AppTheme.inputBg,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color:
                          selected ? AppTheme.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '$year 年',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? AppTheme.primary
                          : AppTheme.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(
                      () => _draft = const PenaltyFilter()),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.inputBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '清除全部',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.labelText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context, _draft),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '套用篩選',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (_draft.activeCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 1),
                            decoration: BoxDecoration(
                              color:
                                  Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              '${_draft.activeCount}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
