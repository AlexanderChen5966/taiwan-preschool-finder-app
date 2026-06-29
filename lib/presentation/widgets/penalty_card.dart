import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/penalty.dart';

class PenaltyCard extends StatelessWidget {
  final Penalty penalty;
  final bool showPreschoolName;
  final bool compact;

  const PenaltyCard({
    super.key,
    required this.penalty,
    this.showPreschoolName = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      final displayType = _displayPenaltyType();
      return GestureDetector(
        onTap: showPreschoolName && penalty.preschoolId.isNotEmpty
            ? () => context.push('/preschool/${penalty.preschoolId}',
                extra: {'name': penalty.preschoolName ?? ''})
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
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  showPreschoolName &&
                                          (penalty.preschoolName ?? '').isNotEmpty
                                      ? penalty.preschoolName!
                                      : penalty.penaltyType,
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
                                penalty.penaltyDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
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
                                child: Text(
                                  displayType,
                                  style: const TextStyle(
                                    color: AppTheme.penaltyRed,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (penalty.penaltyAmount != null)
                                Text(
                                  _amountLabel(penalty.penaltyAmount!),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.penaltyRed,
                                  ),
                                ),
                              if ((penalty.preschoolCity ?? '').isNotEmpty)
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
                                      _locationLabel(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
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

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: showPreschoolName && penalty.preschoolId.isNotEmpty
            ? () => context.push('/preschool/${penalty.preschoolId}',
                extra: {'name': penalty.preschoolName ?? ''})
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      penalty.penaltyDate,
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      penalty.penaltyType,
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ),
                  if (penalty.penaltyAmount != null)
                    Text(
                      '罰鍰 ${_fmt(penalty.penaltyAmount!)} 元',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.error,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
              if (showPreschoolName && penalty.preschoolName != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.school_outlined, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${penalty.preschoolCity ?? ''} ${penalty.preschoolName!}',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              if (penalty.violationLaw != null &&
                  penalty.violationLaw!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text('依據：${penalty.violationLaw!}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
              if (penalty.description != null &&
                  penalty.description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                const Divider(height: 1),
                const SizedBox(height: 6),
                Text(
                  penalty.description!,
                  style:
                      const TextStyle(fontSize: 13, height: 1.5, color: AppTheme.textPrimary),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String _amountLabel(int amount) {
    return '${_fmt(amount)} 元';
  }

  String _locationLabel() {
    final city = penalty.preschoolCity ?? '';
    final district = penalty.preschoolDistrict ?? '';
    final combined = '$city$district';
    return combined.isEmpty ? city : combined;
  }

  String _displayPenaltyType() {
    if (penalty.penaltyAmount != null) {
      return '罰鍰';
    }

    final source = [
      penalty.description,
      penalty.penaltyType,
      penalty.violationLaw,
    ].whereType<String>().join(' ');

    for (final type in const ['減招', '停招', '廢止', '撤銷', '警告']) {
      if (source.contains(type)) {
        return type;
      }
    }
    return '裁罰';
  }
}
