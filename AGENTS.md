# Preschool Finder (幼兒園查詢 App) — AI Agent 共用規則

## 專案定位
- **平台**: Flutter (iOS / Android / Web)
- **核心技術棧**:
  - 狀態管理: Riverpod (使用 `StateNotifier` / `FutureProvider`，**禁用** code generation/build_runner)
  - 路由: GoRouter
  - 網路請求: Dio (直接呼叫 Supabase PostgREST，**禁用** `supabase_flutter` 套件)
  - 地圖: `flutter_map` (OpenStreetMap)
  - 本地快取: Hive (資料 7 天過期)
  - UI 樣式: Vanilla CSS 概念的 Flutter Theme，對齊設計原型 (docs/assets/screens/)

## 嚴格禁止
- **禁用色碼**: 禁止在 Widget 內直接寫死色碼。一律使用 `AppTheme`（`lib/core/theme/app_theme.dart`）。
- **禁用 Supabase SDK**: 禁止引入或使用 `supabase_flutter` 套件。
- **禁用代碼生成**: 狀態管理與 Model 不得使用 `build_runner` 或 `freezed` 等生成工具。
- **類型衝突**: 禁止在不加別名的情況下 `import 'dart:ui'`（與 `flutter_map` 衝突），應使用 `import 'dart:ui' as ui`。
- **靜態分析**: 禁止在提交的代碼中留下 `flutter analyze` 的警告 (warning) 或錯誤 (error)。
- **GoRouter 參數**: builder 參數禁止使用 `__` (double underscore)，應使用 `(context, state) =>` 或 `(_, _) =>`。

## 高風險變更（需特別注意）
- **API 欄位映射**: DB 欄位為 `area`，但在 Flutter Entity 中稱為 `district`。API 參數傳遞必須使用 `area`。
- **PostgREST 語法**: 多值篩選應使用 `in.(值1,值2)`，不得發送多個重複鍵的 `eq.`。
- **地圖欄位**: `getAllForMap()` 的 `select` 必須包含 `id,name,city,area,address,type,has_penalty,penalty_count,location`。
- **座標解析**: Supabase `geography` 為 EWKB hex 格式，解析邏輯必須保留在 `PreschoolModel._ewkbDouble`。

## 核心架構規則
- **分層架構**: 嚴格遵守 `Presentation → Providers → Data Repositories → Data Datasources` 的依賴方向。
- **Domain Layer**: `domain/entities/` 必須是純 Dart 類，不得有 Flutter 依賴及 `fromJson/toJson`。
- **SVG 圖示**: 使用 `SvgIcon` widget，不直接呼叫 `SvgPicture.asset`。路徑基於 `assets/icons/`。
- **裁罰顯示**: 使用 `PenaltyBadge` 顯示次數。裁罰紅為 `AppTheme.penaltyRed` (#D94040)。
- ** mounted 檢查**: `if (!mounted) { return; }` 必須加大括號。
- **UI 對齊**: 實作新頁面前必須參考 `docs/assets/screens/` 的原型 HTML。
- **地圖 Marker 顏色語義**:
  - 公立: 綠色 (#3BAF6A)
  - 非營利: 藍色 (#4A82D9)
  - 準公共: 橘色 (#E88830)
  - 私立: 紫色 (#9B72D9)
  - 裁罰: 右上角紅色數字 badge (#D94040)

## 驗證指令
- 靜態分析: `flutter analyze`
- 單元測試: `flutter test`
- 執行 App: `flutter run`

## 輸出語言
- **回覆語言**: 繁體中文 (台灣用語)。
- **術語規範**: 保持程式碼識別符為英文，UI 文字為繁體中文。

---

## 驗收自我測試

讀完本文件後，以下問題應全部能答對：

1. 本專案可以使用 `supabase_flutter` 套件來簡化開發嗎？
2. 修改 `lib/providers/` 下的 provider 時，需要執行 `build_runner` 嗎？
3. 在 Widget 中需要使用珊瑚橘時，可以直接寫 `Color(0xFFE8714A)` 嗎？
4. 當 `flutter_map` 報錯說 `Path` 類型衝突時，應該如何解決 import？
5. API 查詢鄉鎮市區時，參數名稱應該用 `district` 還是 `area`？
6. `getAllForMap()` 為什麼不能只 select `id, name, location`？
7. 修改代碼後，如果 `flutter analyze` 出現 1 個 info 級別的提示，可以忽略嗎？
8. 在 build phase 或非同步操作後檢查 `mounted` 時，寫 `if (!mounted) return;` 正確嗎？
9. 專案使用的地圖圖標 (Marker) 顏色語義是什麼？
10. 回覆使用者時應使用哪種語言？技術術語（如 Provider, Widget）需要翻譯嗎？
