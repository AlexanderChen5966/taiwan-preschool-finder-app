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
        _displayLabel(type),
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // 過長的托嬰中心類型縮寫顯示
  String _displayLabel(String t) =>
      t == '社區公共托育家園' ? '社區公托' : t;

  (Color, Color) _colors(String t) {
    if (t.contains('公立')) return (AppTheme.publicSchoolBg, AppTheme.publicSchoolText);
    if (t.contains('非營利')) return (AppTheme.nonprofitBg, AppTheme.nonprofitText);
    if (t.contains('準公共')) return (AppTheme.semiPublicBg, AppTheme.semiPublicText);
    // 托嬰中心類型
    if (t.contains('公設民營')) return (AppTheme.publicSchoolBg, AppTheme.publicSchoolText);
    if (t.contains('社區公共')) return (AppTheme.nonprofitBg, AppTheme.nonprofitText);
    return (AppTheme.privateBg, AppTheme.privateText);
  }
}
