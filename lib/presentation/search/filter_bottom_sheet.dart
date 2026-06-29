import 'package:flutter/material.dart';
import '../../core/constants/city_districts.dart';
import '../../core/theme/app_theme.dart';

// 類型 Chip 顏色設定（使用 AppTheme token）
const _typeColors = {
  '公立':   (bg: AppTheme.publicSchoolBg,  text: AppTheme.publicSchoolText),
  '非營利': (bg: AppTheme.nonprofitBg,     text: AppTheme.nonprofitText),
  '準公共': (bg: AppTheme.semiPublicBg,    text: AppTheme.semiPublicText),
  '私立':   (bg: AppTheme.privateBg,       text: AppTheme.privateText),
};

const _sectionLabelStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppTheme.labelText,
  letterSpacing: 0.3,
);

// 底部選單的本地草稿狀態（不對外暴露）
class _Draft {
  final String city;
  final String district;
  final List<String> types;
  final bool penaltyOnly;

  const _Draft({
    this.city = '',
    this.district = '',
    this.types = const [],
    this.penaltyOnly = false,
  });

  _Draft copyWith({
    String? city,
    String? district,
    List<String>? types,
    bool? penaltyOnly,
  }) {
    return _Draft(
      city: city ?? this.city,
      district: district ?? this.district,
      types: types ?? this.types,
      penaltyOnly: penaltyOnly ?? this.penaltyOnly,
    );
  }

  int get activeCount =>
      (city.isNotEmpty ? 1 : 0) +
      (district.isNotEmpty ? 1 : 0) +
      types.length +
      (penaltyOnly ? 1 : 0);
}

class FilterBottomSheet extends StatefulWidget {
  final String initialCity;
  final String initialDistrict;
  final List<String> initialTypes;
  final bool initialPenaltyOnly;

  const FilterBottomSheet({
    super.key,
    this.initialCity = '',
    this.initialDistrict = '',
    this.initialTypes = const [],
    this.initialPenaltyOnly = false,
  });

  static Future<({String city, String district, List<String> types, bool penaltyOnly})?> show(
    BuildContext context, {
    String city = '',
    String district = '',
    List<String> types = const [],
    bool penaltyOnly = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(
        initialCity: city,
        initialDistrict: district,
        initialTypes: types,
        initialPenaltyOnly: penaltyOnly,
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late _Draft _draft;

  @override
  void initState() {
    super.initState();
    _draft = _Draft(
      city: widget.initialCity,
      district: widget.initialDistrict,
      types: List.from(widget.initialTypes),
      penaltyOnly: widget.initialPenaltyOnly,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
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
                  _buildCitySection(),
                  _buildDistrictSection(),
                  _buildSectionDivider(),
                  _buildTypeSection(),
                  _buildSectionDivider(),
                  _buildPenaltyToggle(),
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

  Widget _buildCitySection() {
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
                    district: '',
                  );
                }),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primaryBg : AppTheme.inputBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? AppTheme.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    city,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected ? AppTheme.primary : AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
          ),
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
          ? Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionDivider(),
                  const SizedBox(height: 14),
                  const Text('行政區', style: _sectionLabelStyle),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: (kCityDistricts[_draft.city] ?? []).map((dist) {
                      final sel = _draft.district == dist;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _draft = _draft.copyWith(
                            district: sel ? '' : dist,
                          );
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color:
                                sel ? AppTheme.primaryBg : AppTheme.inputBg,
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
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }

  Widget _buildTypeSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('園所類型', style: _sectionLabelStyle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _typeColors.entries.map((entry) {
              final type = entry.key;
              final colors = entry.value;
              final selected = _draft.types.contains(type);
              return GestureDetector(
                onTap: () => setState(() {
                  final list = List<String>.from(_draft.types);
                  selected ? list.remove(type) : list.add(type);
                  _draft = _draft.copyWith(types: list);
                }),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
                  decoration: BoxDecoration(
                    color: selected ? colors.bg : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected ? colors.text : AppTheme.border,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.text,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: selected
                              ? colors.text
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPenaltyToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.inputBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '只看有裁罰紀錄',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '篩選近 3 年曾受裁罰的園所',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.labelText,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => setState(() =>
                  _draft = _draft.copyWith(penaltyOnly: !_draft.penaltyOnly)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 26,
                decoration: BoxDecoration(
                  color: _draft.penaltyOnly
                      ? AppTheme.primary
                      : AppTheme.toggleInactive,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  alignment: _draft.penaltyOnly
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: AppTheme.border),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _draft = const _Draft()),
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
                  onTap: () => Navigator.pop(context, (
                    city: _draft.city,
                    district: _draft.district,
                    types: _draft.types,
                    penaltyOnly: _draft.penaltyOnly,
                  )),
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
                              color: Colors.white.withValues(alpha: 0.3),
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
