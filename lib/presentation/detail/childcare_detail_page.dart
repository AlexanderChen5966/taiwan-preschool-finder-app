import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/childcare.dart';
import '../../domain/entities/childcare_penalty.dart';
import '../../providers/childcare_providers.dart';
import '../widgets/type_tag.dart';

class ChildcareDetailPage extends ConsumerWidget {
  final String childcareId;
  final String? childcareName;

  const ChildcareDetailPage({
    super.key,
    required this.childcareId,
    this.childcareName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(childcareDetailProvider(childcareId));

    return Scaffold(
      backgroundColor: AppTheme.detailBackground,
      appBar: AppBar(
        title: Text(childcareName ?? '托嬰中心'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      body: detailAsync.when(
        data: (c) {
          if (c == null) {
            return const Center(
              child: Text(
                '找不到此托嬰中心',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            );
          }
          return _DetailBody(
            childcare: c,
            penaltiesAsync: c.hasPenalty
                ? ref.watch(childcarePenaltiesByCenterProvider(c.id))
                : null,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            '載入失敗：$e',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final Childcare childcare;
  final AsyncValue<List<ChildcarePenalty>>? penaltiesAsync;

  const _DetailBody({required this.childcare, this.penaltiesAsync});

  @override
  Widget build(BuildContext context) {
    final c = childcare;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _buildHeaderCard(c),
        const SizedBox(height: 12),
        _buildCapacityCard(c),
        const SizedBox(height: 12),
        _buildInfoCard(context, c),
        const SizedBox(height: 12),
        _buildPenaltyCard(c),
      ],
    );
  }

  Widget _buildHeaderCard(Childcare c) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (c.type != null) TypeTag(type: c.type!),
              if (c.isQuasiPublic) const TypeTag(type: '準公共'),
              if (c.evaluationResult != null && c.evaluationResult!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.nonprofitBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '評鑑 ${c.evaluationResult}',
                    style: const TextStyle(
                      color: AppTheme.nonprofitText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (c.hasPenalty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.penaltyLightBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${c.penaltyCount} 筆裁罰',
                    style: const TextStyle(
                      color: AppTheme.penaltyRed,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // 收托進度看板：進度條 + 大字空位 + 資料即時性警語
  Widget _buildCapacityCard(Childcare c) {
    final total = c.totalCapacity;
    final current = c.currentCapacity;
    final ratio = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
    final hasVacancy = c.vacancy > 0;

    return _SectionCard(
      title: '收托狀況',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hasVacancy ? '尚有 ${c.vacancy} 個空位' : '目前額滿',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: hasVacancy
                      ? AppTheme.publicSchoolText
                      : AppTheme.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '實際收托 $current / 核定 $total 人',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: AppTheme.inputBg,
              valueColor: AlwaysStoppedAnimation<Color>(
                hasVacancy ? AppTheme.publicSchoolText : AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '* 收托人數由各機構自行回報衛福部，實際可能有出入，建議致電確認',
            style: TextStyle(fontSize: 11, color: AppTheme.hintText),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Childcare c) {
    return _SectionCard(
      title: '基本資訊',
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: '地址',
            value: '${c.city}${c.district} ${c.address}',
          ),
          if (c.phone != null && c.phone!.isNotEmpty)
            _InfoRow(
              icon: Icons.phone_outlined,
              label: '電話',
              value: c.phone!,
              onTap: () => _call(c.phone!),
              valueColor: AppTheme.primary,
            ),
          if (c.principal != null && c.principal!.isNotEmpty)
            _InfoRow(
              icon: Icons.person_outline,
              label: '負責人',
              value: c.principal!,
            ),
          _InfoRow(
            icon: Icons.tag_outlined,
            label: '機構代碼',
            value: c.code,
          ),
        ],
      ),
    );
  }

  // 裁罰區塊：有裁罰 → 列出 crc 紀錄明細；無 → 查無 + §107 警語
  Widget _buildPenaltyCard(Childcare c) {
    return _SectionCard(
      title: '裁罰紀錄',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.hasPenalty) ...[
            Text(
              '此機構有 ${c.penaltyCount} 筆公開裁罰紀錄',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.penaltyRed,
              ),
            ),
            const SizedBox(height: 10),
            penaltiesAsync?.when(
                  data: (list) => Column(
                    children: [
                      for (final p in list) _PenaltyItem(penalty: p),
                    ],
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                  error: (e, _) => const Text(
                    '裁罰明細載入失敗',
                    style: TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ) ??
                const SizedBox.shrink(),
          ] else
            const Row(
              children: [
                Icon(Icons.check_circle_outline,
                    size: 18, color: AppTheme.success),
                SizedBox(width: 6),
                Text(
                  '查無公開裁罰紀錄',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          const Text(
            '* 依《兒少權法》§107，托嬰中心僅「停辦」等級處分才會公開揭露，'
            '一般違規不在此列，建議仍向地方社會局查證。',
            style: TextStyle(fontSize: 11, color: AppTheme.hintText, height: 1.5),
          ),
        ],
      ),
    );
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), ''));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _SectionCard({this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

// 詳情頁裁罰明細項（日期 + 違法條文 + 事實摘要）
class _PenaltyItem extends StatelessWidget {
  final ChildcarePenalty penalty;

  const _PenaltyItem({required this.penalty});

  @override
  Widget build(BuildContext context) {
    final p = penalty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.penaltyCardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.penaltyCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.penaltyLightBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  p.penaltyDate.replaceAll('-', '.'),
                  style: const TextStyle(
                    color: AppTheme.penaltyRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if ((p.responsiblePerson ?? '').isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '負責人：${p.responsiblePerson}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          if (p.violationLaw.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              p.violationLaw.replaceAll('｜', '\n'),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: AppTheme.penaltyDescText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if ((p.description ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              p.description!,
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppTheme.textSecondary),
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: valueColor ?? AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
