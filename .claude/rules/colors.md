# 色彩規則

所有顏色統一定義於 `lib/core/theme/app_theme.dart`。禁止在 Widget 內寫死色碼。

## 主色票

| Token | 色碼 | 用途 |
|-------|------|------|
| `AppTheme.primary` | `#E8714A` | 主按鈕、品牌色（珊瑚橘） |
| `AppTheme.primaryDark` | `#D4643E` | 按壓態 |
| `AppTheme.background` | `#FAF7F0` | 頁面主背景（奶白） |
| `AppTheme.cardBackground` | `#FFFFFF` | 卡片、彈窗背景 |
| `AppTheme.textPrimary` | `#2D2523` | 主要內文 |
| `AppTheme.textSecondary` | `#8A7D75` | 輔助說明、佔位文字 |
| `AppTheme.border` | `#EDE8E0` | 卡片邊框、分隔線 |
| `AppTheme.inputBg` | `#F5F2EE` | 搜尋框背景 |
| `AppTheme.penaltyRed` | `#D94040` | 裁罰專用紅（與 error 語義區隔） |
| `AppTheme.error` | `#FC5555` | 系統錯誤狀態 |
| `AppTheme.success` | `#2AA328` | 成功提示 |

## 園所類型標籤色

| 類型 | Bg Token | Text Token | 色碼（bg / text） |
|------|---------|-----------|-----------------|
| 公立 | `AppTheme.publicSchoolBg` | `AppTheme.publicSchoolText` | `#EBF8EF` / `#2E9A5A` |
| 非營利 | `AppTheme.nonprofitBg` | `AppTheme.nonprofitText` | `#EBF1FC` / `#3570C4` |
| 準公共 | `AppTheme.semiPublicBg` | `AppTheme.semiPublicText` | `#FEF2E6` / `#C47020` |
| 私立 | `AppTheme.privateBg` | `AppTheme.privateText` | `#F3EDFB` / `#7C57C4` |

## AppBar 主題

白底深字：`backgroundColor: Colors.white`、`foregroundColor: AppTheme.textPrimary`、`surfaceTintColor: Colors.transparent`

## 例外：Marker 裁罰 Badge

地圖 Marker 的裁罰 badge 顏色使用 `Color(0xFFC42B2B)`（比 penaltyRed 更深），與主圓區分。此為設計刻意選擇，不需加入 AppTheme。
