import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/childcare_penalty.dart';

/// 托嬰中心裁罰卡片。
/// 比對到名冊（isMatched）→ 可點進中心詳情；
/// 未比對到 → 不可點，加「未在立案名冊中」警示；未立案另有高亮標籤。
class ChildcarePenaltyCard extends StatelessWidget {
  final ChildcarePenalty penalty;
  final bool compact;

  const ChildcarePenaltyCard({
    super.key,
    required this.penalty,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = penalty;
    final displayName = p.isMatched ? (p.centerName ?? p.institutionName) : p.institutionName;

    return GestureDetector(
      onTap: p.isMatched
          ? () => context.push('/childcare/${p.childcareId}',
              extra: {'name': p.centerName ?? ''})
          : null,
      child: Container(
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
                    padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 名稱 + 日期
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              p.penaltyDate.replaceAll('-', '.'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        // 標籤列：托嬰中心 badge + 負責人 + 縣市
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.penaltyLightBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '托嬰中心',
                                style: TextStyle(
                                  color: AppTheme.penaltyRed,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if ((p.responsiblePerson ?? '').isNotEmpty)
                              Text(
                                '負責人：${p.responsiblePerson}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            if ((p.centerCity ?? '').isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 10,
                                    color: AppTheme.textSecondary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${p.centerCity}${p.centerDistrict ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        // 違法條文
                        if (!compact && p.violationLaw.isNotEmpty) ...[
                          const SizedBox(height: 7),
                          Text(
                            p.violationLaw.split('｜').last,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        // 未比對到名冊的警示
                        if (!p.isMatched) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: p.isUnregistered
                                  ? AppTheme.penaltyLightBg
                                  : AppTheme.inputBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p.isUnregistered
                                  ? '⚠️ 未立案機構（非法營運，不在立案名冊中）'
                                  : '⚠️ 此機構未在立案名冊中（可能為未立案或已停辦）',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: p.isUnregistered
                                    ? AppTheme.penaltyRed
                                    : AppTheme.textSecondary,
                              ),
                            ),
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
}
