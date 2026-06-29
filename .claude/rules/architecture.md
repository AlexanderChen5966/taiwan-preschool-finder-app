# 架構規則

## 分層依賴方向

```
presentation/ → providers/ → data/repositories/ → data/datasources/
                           ↑
              domain/repositories/（抽象介面）
              domain/entities/（純 Dart，無 Flutter 依賴）
```

## 各層職責

| 層 | 路徑 | 職責 |
|----|------|------|
| Entity | `domain/entities/` | 純 Dart class，無 fromJson/toJson |
| Model | `data/models/` | 繼承 Entity，實作 fromJson/toJson |
| Repository interface | `domain/repositories/` | 抽象方法定義 |
| Repository impl | `data/repositories/` | 實作介面，協調 remote + local datasource |
| Remote datasource | `data/datasources/remote/` | Dio 呼叫 PostgREST，回傳 Model |
| Local datasource | `data/datasources/local/` | Hive 快取，7 天過期 |
| Provider | `providers/` | Riverpod，`FutureProvider` / `StateNotifierProvider` |
| Widget | `presentation/` | 只依賴 provider，不直接呼叫 repository |

## Riverpod 慣例

- 列表資料：`FutureProvider<List<T>>`
- 搜尋/篩選狀態：`StateNotifier<SearchFilter>` + `StateNotifierProvider`
- Provider 定義集中在 `lib/providers/`，不在 Widget 內定義

## 已知 import 衝突

`flutter_map` 導出 `Path<LatLng>`，與 `dart:ui` 的 `Path` 類型衝突。

- 需要 `dart:ui` Path 時：`import 'dart:ui' as ui;` → 使用 `ui.Path()`
- 需要 `dart:ui` ImageFilter 時：`ui.ImageFilter.blur()`
- BackdropFilter widget 來自 `flutter/material.dart`，不受影響

## SVG 圖示使用

使用 `SvgIcon` widget（`lib/presentation/widgets/svg_icon.dart`），不直接呼叫 `SvgPicture.asset`。

| 目錄 | 內容 |
|------|------|
| `assets/icons/tab/` | BottomNav 圖示（home/map/warning/search，各有 `-filled` 版） |
| `assets/icons/ui/` | 頁面內 UI 圖示（location-pin/phone/filter/back-arrow 等） |
| `assets/icons/type-badges/` | 類型標籤圖示 |
| `assets/icons/onboarding/` | Onboarding 插圖 |
| `assets/icons/map/` | 地圖相關圖示 |

## lint 注意事項

- `SwitchListTile` 用 `activeThumbColor`，不用已棄用的 `activeColor`
- GoRouter builder 參數：`(context, state) =>` 或 `(_, _) =>`（不寫 `__`）
- `if (!mounted) return;` 需加大括號：`if (!mounted) { return; }`
