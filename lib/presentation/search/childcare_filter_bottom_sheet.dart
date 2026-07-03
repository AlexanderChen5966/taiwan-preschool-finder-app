import 'package:flutter/material.dart';
import '../../core/constants/city_districts.dart';
import '../../core/theme/app_theme.dart';

// 托嬰中心類型 Chip 顏色（顯示名 → 完整類型值 + 色票）
const _typeOptions = [
  (label: '公設民營', value: '公設民營', bg: AppTheme.publicSchoolBg, text: AppTheme.publicSchoolText),
  (label: '社區公托', value: '社區公共托育家園', bg: AppTheme.nonprofitBg, text: AppTheme.nonprofitText),
  (label: '私立', value: '私立', bg: AppTheme.privateBg, text: AppTheme.privateText),
];

const _evaluationOptions = ['優等', '甲等', '乙等'];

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
  final bool hasVacancy;
  final List<String> evaluations;
  final bool quasiPublicOnly;

  const _Draft({
    this.city = '',
    this.district = '',
    this.types = const [],
    this.hasVacancy = false,
    this.evaluations = const [],
    this.quasiPublicOnly = false,
  });

  _Draft copyWith({
    String? city,
    String? district,
    List<String>? types,
    bool? hasVacancy,
    List<String>? evaluations,
    bool? quasiPublicOnly,
  }) {
    return _Draft(
      city: city ?? this.city,
      district: district ?? this.district,
      types: types ?? this.types,
      hasVacancy: hasVacancy ?? this.hasVacancy,
      evaluations: evaluations ?? this.evaluations,
      quasiPublicOnly: quasiPublicOnly ?? this.quasiPublicOnly,
    );
  }

  int get activeCount =>
      (city.isNotEmpty ? 1 : 0) +
      (district.isNotEmpty ? 1 : 0) +
      types.length +
      evaluations.length +
      (hasVacancy ? 1 : 0) +
      (quasiPublicOnly ? 1 : 0);
}

typedef ChildcareFilterResult = ({
  String city,
  String district,
  List<String> types,
  bool hasVacancy,
  List<String> evaluations,
  bool quasiPublicOnly,
});

class ChildcareFilterBottomSheet extends StatefulWidget {
  final String initialCity;
  final String initialDistrict;
  final List<String> initialTypes;
  final bool initialHasVacancy;
  final List<String> initialEvaluations;
  final bool initialQuasiPublicOnly;

  const ChildcareFilterBottomSheet({
    super.key,
    this.initialCity = '',
    this.initialDistrict = '',
    this.initialTypes = const [],
    this.initialHasVacancy = false,
    this.initialEvaluations = const [],
    this.initialQuasiPublicOnly = false,
  });

  static Future<ChildcareFilterResult?> show(
    BuildContext context, {
    String city = '',
    String district = '',
    List<String> types = const [],
    bool hasVacancy = false,
    List<String> evaluations = const [],
    bool quasiPublicOnly = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChildcareFilterBottomSheet(
        initialCity: city,
        initialDistrict: district,
        initialTypes: types,
        initialHasVacancy: hasVacancy,
        initialEvaluations: evaluations,
        initialQuasiPublicOnly: quasiPublicOnly,
      ),
    );
  }

  @override
  State<ChildcareFilterBottomSheet> createState() =>
      _ChildcareFilterBottomSheetState();
}

class _ChildcareFilterBottomSheetState
    extends State<ChildcareFilterBottomSheet> {
  late _Draft _draft;

  @override
  void initState() {
    super.initState();
    _draft = _Draft(
      city: widget.initialCity,
      district: widget.initialDistrict,
      types: List.from(widget.initialTypes),
      hasVacancy: widget.initialHasVacancy,
      evaluations: List.from(widget.initialEvaluations),
      quasiPublicOnly: widget.initialQuasiPublicOnly,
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
                  _buildEvaluationSection(),
                  _buildSectionDivider(),
                  _buildVacancyToggle(),
                  _buildQuasiPublicToggle(),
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
          const Text('機構類型', style: _sectionLabelStyle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _typeOptions.map((opt) {
              final selected = _draft.types.contains(opt.value);
              return GestureDetector(
                onTap: () => setState(() {
                  final list = List<String>.from(_draft.types);
                  selected ? list.remove(opt.value) : list.add(opt.value);
                  _draft = _draft.copyWith(types: list);
                }),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
                  decoration: BoxDecoration(
                    color: selected ? opt.bg : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected ? opt.text : AppTheme.border,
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
                          color: opt.text,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        opt.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: selected ? opt.text : AppTheme.textPrimary,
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

  Widget _buildEvaluationSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('評鑑等級（可複選）', style: _sectionLabelStyle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _evaluationOptions.map((level) {
              final selected = _draft.evaluations.contains(level);
              return GestureDetector(
                onTap: () => setState(() {
                  final list = List<String>.from(_draft.evaluations);
                  selected ? list.remove(level) : list.add(level);
                  _draft = _draft.copyWith(evaluations: list);
                }),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.nonprofitBg : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color:
                          selected ? AppTheme.nonprofitText : AppTheme.border,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    level,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? AppTheme.nonprofitText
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

  Widget _buildVacancyToggle() {
    return _ToggleTile(
      title: '只看有空缺',
      subtitle: '篩選剩餘可收托人數 > 0 的托嬰中心',
      value: _draft.hasVacancy,
      activeColor: AppTheme.publicSchoolText,
      onChanged: (v) => setState(() => _draft = _draft.copyWith(hasVacancy: v)),
    );
  }

  Widget _buildQuasiPublicToggle() {
    return _ToggleTile(
      title: '只看準公共托嬰中心',
      subtitle: '與政府簽約，家長可申請托育補助',
      value: _draft.quasiPublicOnly,
      activeColor: AppTheme.semiPublicText,
      onChanged: (v) =>
          setState(() => _draft = _draft.copyWith(quasiPublicOnly: v)),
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
                    hasVacancy: _draft.hasVacancy,
                    evaluations: _draft.evaluations,
                    quasiPublicOnly: _draft.quasiPublicOnly,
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

// 開關列（有空缺 / 準公共 共用）
class _ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Color activeColor;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.inputBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.labelText,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => onChanged(!value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 26,
                decoration: BoxDecoration(
                  color: value ? activeColor : AppTheme.toggleInactive,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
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
}
