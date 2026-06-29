import 'package:flutter/material.dart';

class AppTheme {
  // 暖色系主色（珊瑚橘，面向家長）
  static const Color primary = Color(0xFFE8714A);
  static const Color primaryDark = Color(0xFFD4643E);

  // 背景（米白奶油色）
  static const Color background = Color(0xFFFAF7F0);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // 文字
  static const Color textPrimary = Color(0xFF2D2523);
  static const Color textSecondary = Color(0xFF8A7D75);

  // 邊框 / 輸入框
  static const Color border = Color(0xFFEDE8E0);
  static const Color inputBg = Color(0xFFF5F2EE);

  // 系統語義色
  static const Color error = Color(0xFFFC5555);
  static const Color success = Color(0xFF2AA328);

  // 裁罰專用紅（與 error 區隔）
  static const Color penaltyRed = Color(0xFFD94040);

  // 主色淡背景（active chip / filter 狀態）
  static const Color primaryBg = Color(0xFFFEF2EC);

  // 詳細頁 / 裁罰專區
  static const Color detailBackground = Color(0xFFF2EFE8);
  static const Color penaltyListBackground = Color(0xFFF4F1EC);
  static const Color hintText = Color(0xFFB8B0A8);

  // 裁罰 Timeline（詳細頁）
  static const Color penaltyLightBg = Color(0xFFFEF0F0);
  static const Color penaltyCardBorder = Color(0xFFFAE0E0);
  static const Color penaltyCardBg = Color(0xFFFFFAFA);
  static const Color penaltyDescText = Color(0xFF4A4040);
  static const Color infoIconStroke = Color(0xFFE88830);

  // 篩選底部選單
  static const Color labelText = Color(0xFF7A6E66);      // 區塊標籤、清除按鈕文字
  static const Color toggleInactive = Color(0xFFE0DAD4); // 手柄拖曳條、Toggle 未啟用

  // 園所類型標籤色
  static const Color publicSchoolBg = Color(0xFFEBF8EF);
  static const Color publicSchoolText = Color(0xFF2E9A5A);
  static const Color nonprofitBg = Color(0xFFEBF1FC);
  static const Color nonprofitText = Color(0xFF3570C4);
  static const Color nonprofitBorder = Color(0xFFC0D0F0); // 年份篩選 Chip 邊框
  static const Color semiPublicBg = Color(0xFFFEF2E6);
  static const Color semiPublicText = Color(0xFFC47020);
  static const Color privateBg = Color(0xFFF3EDFB);
  static const Color privateText = Color(0xFF7C57C4);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: cardBackground,
        surfaceContainerHighest: background,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF2D2523),
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2D2523),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardBackground,
        selectedItemColor: primary,
        unselectedItemColor: Color(0xFFB8B0A8),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border, width: 1),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      ),
    );
  }
}
