import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/preschool.dart';
import 'type_tag.dart';
import 'penalty_badge.dart';
import 'svg_icon.dart';

class PreschoolCard extends StatelessWidget {
  final Preschool preschool;
  const PreschoolCard({super.key, required this.preschool});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/preschool/${preschool.id}', extra: {'name': preschool.name}),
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
                    preschool.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (preschool.hasPenalty) ...[
                  const SizedBox(width: 8),
                  PenaltyBadge(count: preschool.penaltyCount),
                ],
              ],
            ),
            const SizedBox(height: 6),
            // Row 2：類型 Tag + 地址
            Row(
              children: [
                if (preschool.type != null) ...[
                  TypeTag(type: preschool.type!),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Row(
                    children: [
                      SvgIcon('assets/icons/ui/location-pin.svg', size: 13, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${preschool.city}${preschool.district} ${preschool.address}',
                          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Row 3：電話 + 容量
            if (preschool.phone != null || preschool.capacity != null) ...[
              const SizedBox(height: 5),
              Row(
                children: [
                  if (preschool.phone != null) ...[
                    SvgIcon('assets/icons/ui/phone.svg', size: 13, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(preschool.phone!, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(width: 16),
                  ],
                  if (preschool.capacity != null) ...[
                    const Icon(Icons.people_outline, size: 13, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text('核定 ${preschool.capacity} 人', style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
