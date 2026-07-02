import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/preschool.dart';
import '../../domain/entities/penalty.dart';
import '../../domain/entities/fee.dart';
import '../../providers/preschool_providers.dart';
import '../../providers/penalty_providers.dart';
import '../../providers/fee_providers.dart';
import '../widgets/type_tag.dart';
import '../widgets/svg_icon.dart';

class DetailPage extends ConsumerWidget {
  final String preschoolId;
  final String? preschoolName;

  const DetailPage({
    super.key,
    required this.preschoolId,
    this.preschoolName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preschoolAsync = ref.watch(preschoolDetailProvider(preschoolId));

    return Scaffold(
      backgroundColor: AppTheme.detailBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _DetailAppBar(),
            Expanded(
              child: preschoolAsync.when(
                data: (p) => p == null
                    ? const Center(child: Text('找不到此幼兒園'))
                    : _DetailBody(preschool: p),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('載入失敗：$e')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailAppBar extends StatelessWidget {
  const _DetailAppBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: SvgIcon(
                'assets/icons/ui/back-arrow.svg',
                size: 24,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              '園所詳情',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Padding(
          //   padding: const EdgeInsets.all(10),
          //   child: Icon(
          //     Icons.edit_outlined,
          //     size: 22,
          //     color: AppTheme.primary,
          //   ),
          // ),
        ],
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  final Preschool preschool;

  const _DetailBody({required this.preschool});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final penaltiesAsync = ref.watch(preschoolPenaltiesProvider(preschool.id));
    final feesAsync = ref.watch(feesByPreschoolProvider(preschool.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        _SchoolHeader(preschool: preschool),
        const SizedBox(height: 12),
        _BasicInfoCard(preschool: preschool),
        const SizedBox(height: 12),
        _FeesCard(feesAsync: feesAsync),
        if (preschool.hasPenalty) ...[
          const SizedBox(height: 12),
          _PenaltiesCard(penaltiesAsync: penaltiesAsync),
        ],
        const SizedBox(height: 12),
        const _Footer(),
      ],
    );
  }
}

// ── 園名 Header Card ─────────────────────────────────────────

class _SchoolHeader extends StatelessWidget {
  final Preschool preschool;

  const _SchoolHeader({required this.preschool});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2419).withValues(alpha: 0.07),
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  preschool.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              if (preschool.hasPenalty) ...[
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.penaltyRed,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${preschool.penaltyCount} 筆裁罰',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (preschool.type != null) ...[
            const SizedBox(height: 8),
            TypeTag(type: preschool.type!),
          ],
        ],
      ),
    );
  }
}

// ── 通用區塊卡片 ────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Color iconBg;
  final Widget iconChild;
  final String title;
  final Color titleColor;
  final Widget? trailing;
  final Widget child;

  const _SectionCard({
    required this.iconBg,
    required this.iconChild,
    required this.title,
    this.titleColor = AppTheme.textPrimary,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2419).withValues(alpha: 0.07),
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: iconChild),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ── 基本資訊 ────────────────────────────────────────────────

class _BasicInfoCard extends StatelessWidget {
  final Preschool preschool;

  const _BasicInfoCard({required this.preschool});

  @override
  Widget build(BuildContext context) {
    final rows = [
      _InfoData(
        '地址',
        '${preschool.city}${preschool.district}${preschool.address}',
      ),
      if (preschool.phone != null) _InfoData('電話', preschool.phone!),
      if (preschool.principal != null)
        _InfoData('負責人', preschool.principal!),
      _InfoData('核定人數',
          preschool.capacity != null ? '${preschool.capacity} 人' : '—'),
      _InfoData('機構代碼', preschool.code),
    ];

    return _SectionCard(
      iconBg: AppTheme.semiPublicBg,
      iconChild: const SvgIcon(
        'assets/icons/ui/location-pin.svg',
        size: 16,
        color: AppTheme.infoIconStroke,
      ),
      title: '基本資訊',
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++)
            _InfoRow(
              label: rows[i].label,
              value: rows[i].value,
              showBorder: i < rows.length - 1,
              isPhone: rows[i].label == '電話',
            ),
        ],
      ),
    );
  }
}

class _InfoData {
  final String label;
  final String value;
  const _InfoData(this.label, this.value);
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showBorder;
  final bool isPhone;

  const _InfoRow({
    required this.label,
    required this.value,
    this.showBorder = false,
    this.isPhone = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueWidget = isPhone
        ? GestureDetector(
            onTap: () async {
              final uri = Uri.parse('tel:$value');
              if (await canLaunchUrl(uri)) await launchUrl(uri);
            },
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.primary,
                height: 1.5,
              ),
            ),
          )
        : Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textPrimary,
              height: 1.5,
            ),
          );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: showBorder
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.inputBg),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: valueWidget),
        ],
      ),
    );
  }
}

// ── 收費資訊 ────────────────────────────────────────────────

String _fmtAmount(int? v) {
  if (v == null) return '—';
  final s = v.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '$buf 元';
}

class _FeesCard extends StatefulWidget {
  final AsyncValue<List<Fee>> feesAsync;

  const _FeesCard({required this.feesAsync});

  @override
  State<_FeesCard> createState() => _FeesCardState();
}

class _FeesCardState extends State<_FeesCard> {
  bool _expanded = false;
  String _selectedYear = '';

  @override
  Widget build(BuildContext context) {
    return _buildShell(
      child: widget.feesAsync.when(
        data: _buildInner,
        loading: () => const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        error: (e, _) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            '收費資料載入失敗：$e',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInner(List<Fee> fees) {
    final years = fees.map((f) => f.schoolYear).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    final selectedYear =
        _selectedYear.isEmpty && years.isNotEmpty ? years.first : _selectedYear;

    final yearFees =
        fees.where((f) => f.schoolYear == selectedYear).toList();

    final groups = <String, List<Fee>>{};
    for (final f in yearFees) {
      groups.putIfAbsent(f.ageGroup, () => []).add(f);
    }
    final sortedGroups = groups.keys.toList()..sort();

    if (fees.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text(
          '尚無收費資料',
          style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        if (years.length > 1) ...[
          _YearTabs(
            years: years,
            selected: selectedYear,
            onSelect: (y) => setState(() => _selectedYear = y),
          ),
          const SizedBox(height: 10),
        ],
        if (yearFees.isEmpty)
          const Text(
            '此學年度暫無資料',
            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          )
        else ...[
          const _FeeColumnHeader(),
          for (final group in sortedGroups) ...[
            if (sortedGroups.length > 1)
              _AgeGroupHeader(label: group),
            for (int i = 0; i < groups[group]!.length; i++)
              _FeeRow(
                fee: groups[group]![i],
                showBorder: i < groups[group]!.length - 1 ||
                    group != sortedGroups.last,
              ),
          ],
        ],
      ],
    );
  }

  Widget _buildShell({required Widget child}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2419).withValues(alpha: 0.07),
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.publicSchoolBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: SvgIcon(
                    'assets/icons/ui/document.svg',
                    size: 16,
                    color: AppTheme.publicSchoolText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '收費資訊',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: AnimatedRotation(
                  turns: _expanded ? 0 : -0.5,
                  duration: const Duration(milliseconds: 250),
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppTheme.textSecondary,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: _expanded
                ? child
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}

class _YearTabs extends StatelessWidget {
  final List<String> years;
  final String selected;
  final ValueChanged<String> onSelect;

  const _YearTabs({
    required this.years,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < years.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            GestureDetector(
              onTap: () => onSelect(years[i]),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: years[i] == selected
                      ? AppTheme.primaryBg
                      : AppTheme.inputBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${years[i]} 學年度',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: years[i] == selected
                        ? FontWeight.w500
                        : FontWeight.normal,
                    color: years[i] == selected
                        ? AppTheme.primary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeeColumnHeader extends StatelessWidget {
  const _FeeColumnHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: const [
          Expanded(child: SizedBox()),
          SizedBox(
            width: 64,
            child: Text(
              '半日班',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ),
          SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Text(
              '全日班',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeGroupHeader extends StatelessWidget {
  final String label;

  const _AgeGroupHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 2),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  final Fee fee;
  final bool showBorder;

  const _FeeRow({required this.fee, required this.showBorder});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: showBorder
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.inputBg),
              ),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            child: Text(
              fee.feeItem,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          SizedBox(
            width: 64,
            child: Text(
              _fmtAmount(fee.halfDay1st),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Text(
              _fmtAmount(fee.fullDay1st),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 裁罰 Timeline ───────────────────────────────────────────

class _PenaltiesCard extends StatelessWidget {
  final AsyncValue<List<Penalty>> penaltiesAsync;

  const _PenaltiesCard({required this.penaltiesAsync});

  @override
  Widget build(BuildContext context) {
    return penaltiesAsync.when(
      data: (list) => _SectionCard(
        iconBg: AppTheme.penaltyLightBg,
        iconChild: const SvgIcon(
          'assets/icons/tab/warning.svg',
          size: 16,
          color: AppTheme.penaltyRed,
        ),
        title: '裁罰紀錄',
        titleColor: AppTheme.penaltyRed,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.penaltyLightBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '共 ${list.length} 筆',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.penaltyRed,
            ),
          ),
        ),
        child: list.isEmpty
            ? const Text(
                '無裁罰紀錄',
                style: TextStyle(color: AppTheme.textSecondary),
              )
            : _PenaltyTimeline(penalties: list),
      ),
      loading: () => const _LoadingCard(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _PenaltyTimeline extends StatelessWidget {
  final List<Penalty> penalties;

  const _PenaltyTimeline({required this.penalties});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final p in penalties)
          _TlItem(penalty: p),
      ],
    );
  }
}

class _TlItem extends StatelessWidget {
  final Penalty penalty;

  const _TlItem({required this.penalty});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.penaltyRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.penaltyCardBorder,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      width: 2,
                      color: AppTheme.border,
                      margin: const EdgeInsets.only(top: 4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _TlCard(penalty: penalty),
            ),
          ),
        ],
      ),
    );
  }
}

class _TlCard extends StatelessWidget {
  final Penalty penalty;

  const _TlCard({required this.penalty});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppTheme.penaltyCardBg,
        border: Border.all(color: AppTheme.penaltyCardBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                penalty.penaltyDate,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (penalty.penaltyType.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.penaltyLightBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    penalty.penaltyType,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.penaltyRed,
                    ),
                  ),
                ),
            ],
          ),
          if (penalty.penaltyAmount != null) ...[
            const SizedBox(height: 6),
            Text(
              '${_fmt(penalty.penaltyAmount!)} 元',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.penaltyRed,
              ),
            ),
          ],
          if (penalty.violationLaw != null &&
              penalty.violationLaw!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              penalty.violationLaw!,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (penalty.description != null &&
              penalty.description!.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              penalty.description!,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.penaltyDescText,
                height: 1.5,
              ),
            ),
          ],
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

// ── 頁尾 ────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        '資料來源：全國教保資訊網（教育部）\n裁罰紀錄永久備份，如有疑問請洽主管機關。',
        style: TextStyle(
          fontSize: 12,
          color: AppTheme.textSecondary,
          height: 1.7,
        ),
      ),
    );
  }
}
