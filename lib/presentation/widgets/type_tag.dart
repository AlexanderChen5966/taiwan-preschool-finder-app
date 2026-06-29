import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class TypeTag extends StatelessWidget {
  final String type;

  const TypeTag({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        type,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  (Color, Color) _colors(String t) {
    if (t.contains('公立')) return (AppTheme.publicSchoolBg, AppTheme.publicSchoolText);
    if (t.contains('非營利')) return (AppTheme.nonprofitBg, AppTheme.nonprofitText);
    if (t.contains('準公共')) return (AppTheme.semiPublicBg, AppTheme.semiPublicText);
    return (AppTheme.privateBg, AppTheme.privateText);
  }
}
