import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/childcare.dart';
import 'type_tag.dart';
import 'penalty_badge.dart';
import 'svg_icon.dart';

class ChildcareCard extends StatelessWidget {
  final Childcare childcare;
  const ChildcareCard({super.key, required this.childcare});

  @override
  Widget build(BuildContext context) {
    final c = childcare;
    final hasVacancy = c.vacancy > 0;
    return GestureDetector(
      onTap: () => context.push('/childcare/${c.id}', extra: {'name': c.name}),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D2419).withValues(alpha: 0.06),
              blurRadius: 5,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1：名稱 + 裁罰 badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    c.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (c.hasPenalty) ...[
                  const SizedBox(width: 8),
                  PenaltyBadge(count: c.penaltyCount),
                ],
              ],
            ),
            const SizedBox(height: 6),
            // Row 2：類型 Tag + 地址
            Row(
              children: [
                if (c.type != null) ...[
                  TypeTag(type: c.type!),
                  const SizedBox(width: 8),
                ],
                if (c.isQuasiPublic) ...[
                  const TypeTag(type: '準公共'),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Row(
                    children: [
                      SvgIcon('assets/icons/ui/location-pin.svg',
                          size: 13, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${c.city}${c.district} ${c.address}',
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Row 3：剩餘空位（綠）+ 最新評鑑（藍）
            Row(
              children: [
                Text(
                  hasVacancy ? '剩餘空位：${c.vacancy} 人' : '目前額滿',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: hasVacancy
                        ? AppTheme.publicSchoolText
                        : AppTheme.textSecondary,
                  ),
                ),
                if (c.evaluationResult != null &&
                    c.evaluationResult!.isNotEmpty) ...[
                  const SizedBox(width: 16),
                  Text(
                    '最新評鑑：${c.evaluationResult}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.nonprofitText,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
