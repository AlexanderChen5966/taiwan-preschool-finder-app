# 幼兒園查詢 App

跨平台（iOS / Android）Flutter 應用程式，整合全國教保資訊網資料，讓家長能快速查詢幼兒園基本資訊、收費標準與裁罰紀錄。

## 功能

- **搜尋頁**：關鍵字搜尋 + 縣市／行政區／類型篩選
- **園所詳情頁**：基本資訊、收費資訊（學年度切換）、裁罰時間軸
- **地圖頁**：OpenStreetMap，依類型著色 Marker，點擊顯示摘要卡片
- **首頁**：最新裁罰 Feed，快速掌握全台動態
- **裁罰專區**：全台裁罰列表，支援縣市／行政區／年份篩選

## 技術棧

| 項目 | 技術 |
|------|------|
| 框架 | Flutter (iOS / Android) |
| 狀態管理 | Riverpod (`StateNotifier` / `FutureProvider`) |
| 路由 | GoRouter |
| 網路 | Dio → Supabase PostgREST |
| 地圖 | flutter_map (OpenStreetMap) |
| 本地快取 | Hive（7 天過期） |

## 環境設定

1. 複製 `.env.example` 為 `.env`，填入 Supabase 金鑰：

```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

2. 安裝套件：

```bash
flutter pub get
```

3. 執行：

```bash
flutter run
```

## 開發規範

詳見 [AGENTS.md](AGENTS.md) 與 `.claude/rules/`：

- 禁止在 Widget 內寫死色碼，統一使用 `AppTheme`
- 禁止引入 `supabase_flutter`，直接呼叫 PostgREST
- 禁止使用 `build_runner` / `freezed`
- 提交前執行 `flutter analyze`，不得有 warning / error

## 文件

| 文件 | 內容 |
|------|------|
| `docs/幼兒園查詢App_MVP需求文件.md` | 功能需求與業務邏輯 |
| `docs/幼兒園查詢App_Supabase設定紀錄.md` | DB Schema、RLS、爬蟲紀錄 |
| `docs/shared/flutter_ui_redesign.md` | UI 重設計任務清單 |
| `docs/assets/screens/` | UI 設計原型 HTML |
