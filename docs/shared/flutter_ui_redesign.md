**優先級：** High
**建立日期：** 2026-06-08
**完成日期：** 2026-06-08
**狀態：** ✅ 全部完成（2026-06-10）
**影響路徑：**
- `lib/core/theme/app_theme.dart`
- `lib/presentation/widgets/` (新增 SvgIcon、PenaltyBadge；修改 PreschoolCard、TypeTag)
- `lib/presentation/shell/app_shell.dart`
- `lib/presentation/search/search_page.dart` (新增 FilterBottomSheet)
- `lib/presentation/onboarding/onboarding_page.dart` (新建)
- `lib/app.dart` (新增 Onboarding 路由)
- `lib/presentation/map/map_page.dart` (地圖強化)
- `pubspec.yaml` (flutter_svg 已加入)

---

# Flutter UI Redesign — 對齊設計原型

## 背景

設計原型已完成（`docs/assets/preschool-finder-app-prototype.html`，含 6 個畫面）。
現有 Flutter 程式碼功能正確，但視覺與原型有落差，需逐步對齊。

SVG 圖示已備妥於 `assets/icons/`，`flutter_svg ^2.3.0` 已加入 `pubspec.yaml`。

---

## 現況 vs 目標對照

| 項目 | 現況 | 目標（原型） |
|------|------|------------|
| 主色 | `#F4845F` | `#E8714A` |
| 背景 | `#FFF8F0` | `#FAF7F0` |
| 裁罰紅 | `#FC5555`（error） | `#D94040` |
| 文字主色 | `#2D2D2D` | `#2D2523` |
| 文字副色 | `#757575` | `#8A7D75` |
| 邊框色 | 無定義 | `#EDE8E0` |
| AppBar | 主色底白字 | 白底深字 |
| Bottom Nav | Material Icons | SVG assets |
| 裁罰 Badge | `AppTheme.error` 圓 | `#D94040` 圓 |
| FilterBottomSheet | 不存在 | 縣市→區連動 + 類型 Chip + Switch |
| Onboarding | 不存在 | 3 頁滑動，首次開啟顯示 |

---

## Task 1：更新 AppTheme ✅

**檔案：** `lib/core/theme/app_theme.dart`

### 色票修改

```dart
// 修改前 → 修改後
static const Color primary       = Color(0xFFF4845F); // → Color(0xFFE8714A)
static const Color primaryDark   = Color(0xFFD9613D); // → Color(0xFFD4643E)
static const Color background    = Color(0xFFFFF8F0); // → Color(0xFFFAF7F0)
static const Color textPrimary   = Color(0xFF2D2D2D); // → Color(0xFF2D2523)
static const Color textSecondary = Color(0xFF757575); // → Color(0xFF8A7D75)
static const Color error         = Color(0xFFFC5555); // 保留（系統錯誤用）

// 新增
static const Color penaltyRed    = Color(0xFFD94040); // 裁罰專用紅（不同於 error）
static const Color border        = Color(0xFFEDE8E0); // 卡片邊框、分隔線
static const Color inputBg       = Color(0xFFF5F2EE); // 搜尋框背景
```

### 類型標籤色修改（對齊原型）

```dart
// 公立
static const Color publicSchoolBg   = Color(0xFFEBF8EF); // → 淡綠
static const Color publicSchoolText = Color(0xFF2E9A5A); // → 深綠

// 非營利
static const Color nonprofitBg   = Color(0xFFEBF1FC); // → 淡藍
static const Color nonprofitText = Color(0xFF3570C4); // → 深藍

// 準公共
static const Color semiPublicBg   = Color(0xFFFEF2E6); // → 淡橘
static const Color semiPublicText = Color(0xFFC47020); // → 深橘

// 私立
static const Color privateBg   = Color(0xFFF3EDFB); // → 淡紫
static const Color privateText = Color(0xFF7C57C4); // → 深紫
```

### AppBar 主題修改（白底深字）

```dart
appBarTheme: const AppBarTheme(
  backgroundColor: Colors.white,        // 改為白底
  foregroundColor: Color(0xFF2D2523),   // 深色文字/圖示
  elevation: 0,
  centerTitle: false,
  surfaceTintColor: Colors.transparent,
  titleTextStyle: TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: Color(0xFF2D2523),
  ),
),
```

### Card 主題修改

```dart
cardTheme: CardThemeData(
  color: Colors.white,
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    side: const BorderSide(color: Color(0xFFEDE8E0), width: 1),
  ),
  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
),
```

---

## Task 2：建立共用 Widget ✅

### 2a. SvgIcon（`lib/presentation/widgets/svg_icon.dart`）

```dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgIcon extends StatelessWidget {
  final String path;
  final double size;
  final Color? color;

  const SvgIcon(this.path, {super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path,
      width: size,
      height: size,
      colorFilter: color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
    );
  }
}
```

### 2b. PenaltyBadge（`lib/presentation/widgets/penalty_badge.dart`）

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PenaltyBadge extends StatelessWidget {
  final int count;
  const PenaltyBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(
        color: AppTheme.penaltyRed,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
```

---

## Task 3：強化 PreschoolCard ✅

**檔案：** `lib/presentation/widgets/preschool_card.dart`

主要變更：
1. 移除 `Card` wrapper，改用 `Container` + 手動邊框（對齊原型卡片樣式）
2. `penalty badge` 改用 `PenaltyBadge` widget（顏色從 `error` 改為 `penaltyRed`）
3. 地址 / 電話圖示改用 `SvgIcon`

```dart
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
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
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
```

---

## Task 4：更新底部導覽列 ✅

**檔案：** `lib/presentation/shell/app_shell.dart`

改用 `SvgIcon`，active/inactive 靠 `color` 參數控制：

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/svg_icon.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final idx = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: idx,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: const Color(0xFFB8B0A8),
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          onTap: (i) => navigationShell.goBranch(i, initialLocation: i == idx),
          items: [
            BottomNavigationBarItem(
              icon: SvgIcon('assets/icons/tab/home.svg', size: 24, color: const Color(0xFFB8B0A8)),
              activeIcon: SvgIcon('assets/icons/tab/home-filled.svg', size: 24, color: AppTheme.primary),
              label: '首頁',
            ),
            BottomNavigationBarItem(
              icon: SvgIcon('assets/icons/tab/map.svg', size: 24, color: const Color(0xFFB8B0A8)),
              activeIcon: SvgIcon('assets/icons/tab/map-filled.svg', size: 24, color: AppTheme.primary),
              label: '地圖',
            ),
            BottomNavigationBarItem(
              icon: SvgIcon('assets/icons/tab/warning.svg', size: 24, color: const Color(0xFFB8B0A8)),
              activeIcon: SvgIcon('assets/icons/tab/warning-filled.svg', size: 24, color: AppTheme.primary),
              label: '裁罰專區',
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Task 5：實作 FilterBottomSheet ✅

**新建：** `lib/presentation/search/filter_bottom_sheet.dart`

### 資料結構

```dart
class SearchFilter {
  final String city;
  final List<String> districts;
  final List<String> types;   // '公立'/'非營利'/'準公共'/'私立'
  final bool penaltyOnly;

  const SearchFilter({
    this.city = '',
    this.districts = const [],
    this.types = const [],
    this.penaltyOnly = false,
  });

  SearchFilter copyWith({...}) { ... }

  bool get isEmpty => city.isEmpty && districts.isEmpty && types.isEmpty && !penaltyOnly;
  int get activeCount => (city.isNotEmpty ? 1 : 0) + districts.length + types.length + (penaltyOnly ? 1 : 0);
}
```

### 縣市 → 鄉鎮市區對照表（靜態 Map）

```dart
const Map<String, List<String>> kCityDistricts = {
  '台北市': ['中正區','大同區','中山區','松山區','大安區','萬華區','信義區','士林區','北投區','內湖區','南港區','文山區'],
  '新北市': ['板橋區','三重區','中和區','永和區','新莊區','新店區','土城區','樹林區','汐止區','淡水區','林口區','三峽區','鶯歌區'],
  '桃園市': ['桃園區','中壢區','八德區','蘆竹區','大溪區','龜山區','楊梅區','平鎮區'],
  '台中市': ['中區','東區','南區','西區','北區','西屯區','南屯區','北屯區','豐原區','大里區','太平區'],
  '台南市': ['東區','南區','北區','安平區','安南區','永康區','歸仁區','新化區'],
  '高雄市': ['鹽埕區','鼓山區','左營區','楠梓區','三民區','新興區','苓雅區','前鎮區','小港區','鳳山區'],
  // ... 其餘 16 縣市
};
```

### Widget 骨架

```dart
class FilterBottomSheet extends StatefulWidget {
  final SearchFilter initialFilter;
  const FilterBottomSheet({super.key, required this.initialFilter});

  static Future<SearchFilter?> show(BuildContext context, SearchFilter current) {
    return showModalBottomSheet<SearchFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(initialFilter: current),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late SearchFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildHandle(),
            _buildHeader(),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  _buildCitySection(),       // 4 欄 Wrap 格
                  if (_draft.city.isNotEmpty) _buildDistrictSection(), // 連動
                  const Divider(height: 1),
                  _buildTypeSection(),       // 多選 Chip（帶顏色）
                  const Divider(height: 1),
                  _buildPenaltyToggle(),     // Switch
                ],
              ),
            ),
            _buildFooter(),                  // 清除 + 套用
          ],
        ),
      ),
    );
  }

  // 縣市選擇：4 欄 Wrap
  Widget _buildCitySection() { ... }

  // 行政區：選縣市後顯示
  Widget _buildDistrictSection() { ... }

  // 類型多選 Chip
  Widget _buildTypeSection() {
    // 每個 Chip 帶 ColorDot
    final types = ['公立', '非營利', '準公共', '私立'];
    // 顏色由 AppTheme 對應
  }

  // 裁罰 Switch
  Widget _buildPenaltyToggle() {
    return SwitchListTile(
      title: const Text('只看有裁罰紀錄', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: const Text('篩選近 3 年曾受裁罰的園所', style: TextStyle(fontSize: 12)),
      value: _draft.penaltyOnly,
      activeColor: AppTheme.primary,
      onChanged: (v) => setState(() => _draft = _draft.copyWith(penaltyOnly: v)),
    );
  }

  // 底部按鈕
  Widget _buildFooter() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _draft = const SearchFilter()),
                child: const Text('清除全部'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, _draft),
                child: Text('套用篩選${_draft.activeCount > 0 ? " (${_draft.activeCount})" : ""}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 呼叫方式（在 SearchPage 中）

```dart
// 按下篩選按鈕時
final result = await FilterBottomSheet.show(context, currentFilter);
if (result != null) {
  ref.read(searchNotifierProvider.notifier).applyFilter(result);
}
```

---

## Task 6：Onboarding 引導頁 ✅

**新建：** `lib/presentation/onboarding/onboarding_page.dart`

### 邏輯

- 首次安裝時顯示（用 `shared_preferences` 或 `Hive` 存 flag `onboarding_done`）
- 3 頁 `PageView`，底部有 dots + 下一步/開始使用按鈕
- 完成後設 flag → 跳轉首頁

### 需新增依賴

```yaml
# pubspec.yaml
shared_preferences: ^2.3.2
```

### 路由設定（`lib/app.dart`）

```dart
// 在 GoRouter 的 redirect 判斷中加入
redirect: (context, state) async {
  final prefs = await SharedPreferences.getInstance();
  final done = prefs.getBool('onboarding_done') ?? false;
  if (!done && state.matchedLocation != '/onboarding') return '/onboarding';
  return null;
},

// 加入路由
GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
```

### 3 個 Slide 內容

| 頁次 | 標題 | 說明 | 圖示 |
|------|------|------|------|
| 1 | 快速找到附近幼兒園 | 依縣市、地區搜尋，或開啟定位找附近園所 | `Icons.location_on` + 主色 |
| 2 | 收費與裁罰透明公開 | 查看收費標準及政府裁罰紀錄，歷史永久備份 | `Icons.shield_outlined` + 綠色 |
| 3 | 離線也能瀏覽 | 查詢過的資料自動儲存，沒有網路也能查看 | `Icons.cloud_download_outlined` + 藍色 |

---

## Task 7：搜尋頁接入 FilterBottomSheet ✅

**檔案：** `lib/presentation/search/search_page.dart`

變更：
1. 現有 `DropdownButtonFormField`（縣市下拉）改為「篩選」按鈕，點擊開 FilterBottomSheet
2. `SearchNotifier` 新增 `applyFilter(SearchFilter)` 方法
3. 篩選器按鈕顯示 active 條件數 badge

---

## 驗收清單

### AppTheme
- [x] 主色 primary 顯示為 #E8714A（珊瑚橘，比現有更深）
- [x] 背景色 #FAF7F0（奶白）
- [x] AppBar 為白底深字
- [x] Card 帶細邊框，無陰影

### 共用 Widget
- [x] `SvgIcon` 可正確載入 `assets/icons/` 下各 SVG
- [x] `PenaltyBadge(count: 0)` 不顯示任何元素
- [x] `PenaltyBadge(count: 3)` 顯示紅圓數字

### PreschoolCard
- [x] 類型標籤顏色正確（公立綠 / 非營利藍 / 準公共橘 / 私立紫）
- [x] 有裁罰時顯示紅色圓形 badge，顯示次數
- [x] 電話用 SVG phone icon（非 Material Icon）
- [x] 地址用 SVG location-pin（非 Material Icon）
- [x] 卡片圓角 14px、帶細邊框

### Bottom Nav
- [x] 三個 tab 使用 SVG 圖示
- [x] Active tab 顯示主色，Inactive 顯示灰色
- [x] 切換 tab 圖示正確切換 filled/outline

### FilterBottomSheet
- [x] 點擊篩選按鈕從底部滑入
- [x] 選縣市後鄉鎮市區列表顯示
- [x] 類型可多選，選中帶對應顏色
- [x] 裁罰 Switch 可切換
- [x] 「清除全部」重置所有選項
- [x] 「套用篩選」關閉 sheet 並更新搜尋結果
- [x] 篩選按鈕顯示 active 條件數

### Onboarding
- [x] 首次安裝開啟 App 時顯示
- [x] 3 頁可滑動，底部有 dot 指示器
- [x] 「跳過」直接進入首頁並記錄 flag
- [x] 「開始使用」進入首頁並記錄 flag
- [x] 第二次開啟 App 不再顯示

### 地圖頁強化（Task 8）
- [x] 地圖上方類型篩選 Chip（多選）
- [x] Marker 有裁罰時顯示紅色小圓 badge
- [x] 摘要卡片包含 TypeTag + PenaltyBadge + 地址

### 地圖 Pin Bug Fix
- [x] Supabase `geography` 欄位以 EWKB hex 格式回傳，原 parser 無法解析導致全部 Marker 不顯示；新增 EWKB hex → IEEE 754 double 解析邏輯（`preschool_model.dart`）（2026-06-08）

### 地圖頁原型對齊（Task 9）
- [x] 全螢幕地圖（移除 AppBar，定位按鈕改為浮動）
- [x] Filter Chip 改水平滑動列，新增「全部」與「有裁罰」兩個 Chip，加毛玻璃效果
- [x] Marker 改為圓形 + 中心白點（移除 school icon），裁罰 badge 顯示次數
- [x] 摘要卡片加拖曳把手、距離資訊、右側「查看詳情」CTA 按鈕

---

## Task 8：強化地圖頁 ✅

**檔案：** `lib/presentation/map/map_page.dart`

### 背景

目前地圖頁只有基本 Marker（顏色區分有無裁罰）與簡易摘要卡片，缺少原型規格中的三項功能。

### 現況 vs 目標對照

| 項目 | 現況 | 目標 |
|------|------|------|
| 類型篩選 | 無 | 地圖上方 4 個 Chip，多選，即時過濾 Marker |
| Marker 樣式 | 單色 Icon | 圓形底色 + 有裁罰時右上角紅色小圓 badge |
| 摘要卡片 | 名稱 + 縣市區 + 裁罰文字 | 名稱 + TypeTag + PenaltyBadge + 地址 |

### 8a. 類型篩選 Chip

在地圖左上角浮層放置 4 個類型 Chip，選中/取消選中即時過濾 Marker。

```dart
// 狀態
Set<String> _selectedTypes = {};

// 過濾邏輯（在 _buildMarkers 中套用）
final filtered = _selectedTypes.isEmpty
    ? list
    : list.where((p) => p.type != null && _selectedTypes.contains(p.type)).toList();
```

Chip 樣式沿用 `AppTheme` 類型色（選中時帶底色，未選中為 `inputBg`）：

```dart
// 位置：Stack 內 Positioned(top: 8, left: 8)
Wrap(
  spacing: 6,
  children: ['公立', '非營利', '準公共', '私立'].map((type) {
    final selected = _selectedTypes.contains(type);
    final (bg, fg) = _typeChipColors(type);   // 對應 AppTheme 色
    return GestureDetector(
      onTap: () => setState(() {
        selected ? _selectedTypes.remove(type) : _selectedTypes.add(type);
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? bg : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? fg : AppTheme.border),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Text(type, style: TextStyle(fontSize: 12, color: selected ? fg : AppTheme.textSecondary)),
      ),
    );
  }).toList(),
)
```

### 8b. Marker 樣式強化

改為圓形底色 + 裁罰紅圓 badge，取代目前純 Icon 方案：

```dart
class _MarkerIcon extends StatelessWidget {
  final bool hasPenalty;
  final String? type;

  @override
  Widget build(BuildContext context) {
    final color = hasPenalty ? AppTheme.penaltyRed : AppTheme.primary;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: const Icon(Icons.school, size: 16, color: Colors.white),
        ),
        if (hasPenalty)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: AppTheme.penaltyRed,
                shape: BoxShape.circle,
                border: BorderList.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
```

> 注意：`hasPenalty` 為 true 時整個圓已是紅色，badge 作為視覺強調輔助，可評估是否保留。

### 8c. 摘要卡片強化

引入 `TypeTag` 與 `PenaltyBadge`，取代純文字顯示：

```dart
// import type_tag.dart, penalty_badge.dart

Row(
  children: [
    if (p.type != null) TypeTag(type: p.type!),
    const Spacer(),
    PenaltyBadge(count: p.penaltyCount),
  ],
),
const SizedBox(height: 6),
Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
const SizedBox(height: 4),
Row(
  children: [
    const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.textSecondary),
    const SizedBox(width: 4),
    Expanded(
      child: Text(
        '${p.city}${p.district} ${p.address}',
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ],
),
```

---

## Task 10：Onboarding 原型對齊 ✅ 已完成

**完成日期：** 2026-06-09
**狀態：** ✅ 已完成

**原型：** `docs/assets/screens/01-onboarding.html`
**檔案：** `lib/presentation/onboarding/onboarding_page.dart`

### 現況 vs 原型對照

| 項目 | 現況（Flutter） | 目標（原型） |
|------|----------------|------------|
| 圖示圈尺寸 | 120×120px | **176×176px** |
| 圖示圈背景色 | `iconColor.withAlpha(0.12)`（統一半透明） | Slide 1: `#FEF2E6`（暖橘）、Slide 2: `#EBF8EF`（淡綠）、Slide 3: `#EBF1FC`（淡藍） |
| 圖示內容 | Material Icons（`Icons.location_on` 等） | **自定義 SVG 插圖**（搜尋放大鏡+定位 Pin、盾牌+勾勾、雲朵+箭頭）96×96px |
| 標題字級 | 22px | **24px** |
| 說明文案 | 簡短版（無「地圖上一目了然」等尾句） | 完整版（見下方） |
| Dot 指示器 active 寬度 | 20px | **24px** |
| Dot 指示器 inactive 色 | `#DDD8D0` | `#EDE8E1` |
| 跳過按鈕位置 | 右上角 `TextButton`（SafeArea 內） | **左下角**，與 Dots 和「下一頁」同列 |
| 按鈕文案 | 「下一步」/「開始使用」 | 「下一頁」/「開始使用」 |
| 按鈕寬度 | 全寬 `SizedBox(width: double.infinity)` | **自適應寬度** `min-width: 88px` 圓角膠囊 |
| 底部佈局 | 垂直排列：Dots → 間距 → 全寬按鈕 | **水平排列三欄**：跳過（左）+ Dots（中）+ 下一頁（右），高度 110px |
| 滑動動畫曲線 | `Curves.easeInOut`（300ms） | `cubic-bezier(.22,1,.36,1)`（500ms）— 更彈性的 ease-out |

### 具體修改項目

#### 10a. 圖示圈放大 + 指定背景色

```dart
// 每個 Slide 增加 ringColor 屬性
class _Slide {
  final String svgAsset;     // 改為 SVG 路徑
  final Color ringColor;     // 圓圈背景色
  final String title;
  final String description;
  ...
}

static const _slides = [
  _Slide(
    svgAsset: 'assets/icons/onboarding/slide1_search.svg', // 需新建
    ringColor: Color(0xFFFEF2E6),
    title: '快速找到附近幼兒園',
    description: '依縣市、地區搜尋，或開啟定位找你附近的園所，地圖上一目了然',
  ),
  _Slide(
    svgAsset: 'assets/icons/onboarding/slide2_shield.svg',
    ringColor: Color(0xFFEBF8EF),
    title: '收費與裁罰透明公開',
    description: '查看各園所收費標準及政府裁罰紀錄，歷史紀錄永久備份，幫助做出安心選擇',
  ),
  _Slide(
    svgAsset: 'assets/icons/onboarding/slide3_cloud.svg',
    ringColor: Color(0xFFEBF1FC),
    title: '離線也能瀏覽',
    description: '查詢過的園所資料自動存到裝置，沒有網路時也能隨時查看，資料 7 天自動更新',
  ),
];
```

圖示圈 Widget 改為：

```dart
Container(
  width: 176,   // 放大：120 → 176
  height: 176,
  decoration: BoxDecoration(
    color: slide.ringColor,   // 個別指定背景色
    shape: BoxShape.circle,
  ),
  child: Center(
    child: SvgPicture.asset(slide.svgAsset, width: 96, height: 96),
  ),
),
```

#### 10b. 底部佈局改為三欄水平

原型底部結構：`跳過（左）| Dots（中）| 下一頁/開始使用（右）`

```dart
// 取代現有的 Column(children: [dots, spacing, full-width-button])
SizedBox(
  height: 110,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // 左：跳過
        SizedBox(
          width: 56,
          child: isLast
            ? const SizedBox.shrink()
            : GestureDetector(
                onTap: _finish,
                child: const Text('跳過', style: TextStyle(fontSize: 15, color: Color(0xFF7A6E66))),
              ),
        ),
        // 中：Dots
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            _slides.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == i ? 24 : 8,  // 20 → 24
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == i ? AppTheme.primary : const Color(0xFFEDE8E1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        // 右：下一頁 / 開始使用
        ElevatedButton(
          onPressed: _next,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            minimumSize: const Size(88, 0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          child: Text(isLast ? '開始使用' : '下一頁'),
        ),
      ],
    ),
  ),
),
```

#### 10c. 滑動動畫曲線

```dart
_controller.nextPage(
  duration: const Duration(milliseconds: 500),  // 300 → 500
  curve: const Cubic(0.22, 1, 0.36, 1),         // easeInOut → 彈性 ease-out
);
```

#### 10d. 需新增的 SVG 資源（3 個）

| 檔案 | 說明 | 尺寸 |
|------|------|------|
| `assets/icons/onboarding/slide1_search.svg` | 搜尋放大鏡 + 定位 Pin 組合圖示 | 96×96 |
| `assets/icons/onboarding/slide2_shield.svg` | 盾牌 + 綠色勾勾 | 96×96 |
| `assets/icons/onboarding/slide3_cloud.svg` | 雲朵 + 向上箭頭 | 96×96 |

從原型 HTML 內的 `<svg>` 直接匯出即可。

### 驗收清單

- [x] 首頁顯示 3 頁 onboarding
- [x] 3 個 slide 使用 SVG 圖示與對應圓形底色
- [x] 圖示圈尺寸為 176×176，圖示本體為 96×96
- [x] 標題字級調整為 24px
- [x] 說明文案完整對齊原型
- [x] 底部操作列為「跳過 / Dots / 下一頁」三欄水平布局
- [x] Dot active 寬度為 24px、inactive 顏色為 `#EDE8E1`
- [x] 下一頁按鈕為圓角膠囊且自適應寬度
- [x] 滑動動畫曲線調整為 `cubic-bezier(.22,1,.36,1)`、500ms
- [x] 結束後正確寫入 `onboarding_done` 並導向首頁

---

## Task 11：首頁原型對齊 ✅ 已完成

**完成日期：** 2026-06-09
**狀態：** ✅ 已完成

**原型：** `docs/assets/screens/02-home.html`
**檔案：** `lib/presentation/home/home_page.dart`

### 現況 vs 原型對照

| 項目 | 現況（Flutter） | 目標（原型） |
|------|----------------|------------|
| AppBar | Material `AppBar(title: '幼兒園查詢')` + 搜尋 IconButton | **無 AppBar**，改用自定義 Header 區塊 |
| Logo 區塊 | 不存在 | 橘色圓角圖示（38×38, border-radius: 11px, bg: `#E8714A`）+ 白底定位 pin SVG + 「幼兒園查詢」標題 + 「全台 8,600+ 園所資料」副標 |
| 通知鈴鐺 | 不存在 | Header 右側 24×24 通知鈴鐺 SVG |
| 搜尋欄樣式 | `Container` + 灰色 `Icons.search` + 灰邊框 `#E0E0E0` | 白底 + `1.5px solid #EDE8E1` + `border-radius: 14px` + `padding: 11px 14px` + `box-shadow: 0 1px 4px rgba(45,36,25,.06)` |
| 搜尋欄 Placeholder | 「搜尋幼兒園名稱或地區...」 | 「搜尋園所名稱或地址…」 |
| 區段標題行 | 只有「最新裁罰紀錄」文字 | 左：「最新裁罰紀錄」17px w600 + 右：「查看全部」按鈕（`#E8714A`） |
| 裁罰卡片 | 使用 `PenaltyCard` Widget | 自定義卡片：白底 14px 圓角 + **左邊框 3.5px solid `#D94040`** + 園名 + 日期 + 裁罰類型 Badge + 金額 + 縣市區 |
| 背景色 | `AppTheme.background`（整頁統一） | 整頁統一使用 `AppTheme.background` |

### 具體修改項目

#### 11a. 移除 AppBar，新增自定義 Header

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final latestAsync = ref.watch(latestPenaltiesProvider);
  return Scaffold(
    backgroundColor: AppTheme.background,
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(latestPenaltiesProvider.future),
        color: AppTheme.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: const _Header()),
            SliverToBoxAdapter(
              child: _SearchBar(onTap: () => context.go('/search')),
            ),
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: '最新裁罰紀錄',
                onViewAll: () => context.go('/penalties'),
              ),
            ),
            latestAsync.when(
              data: (list) {
                final items = list.take(5).toList();
                if (items.isEmpty) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('目前無裁罰紀錄')),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => PenaltyCard(
                      penalty: items[i],
                      showPreschoolName: true,
                      compact: true,
                    ),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(latestPenaltiesProvider),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    ),
  );
}
```

#### 11b. Logo 區塊（新建 Widget）

```dart
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          // Logo 圖示
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.primary,        // #E8714A
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Center(
              child: SvgIcon('assets/icons/ui/logo-pin.svg', size: 22),
            ),
          ),
          const SizedBox(width: 10),
          // 文字
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('幼兒園查詢', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                SizedBox(height: 1),
                Text('全台 8,600+ 園所資料', style: TextStyle(fontSize: 11, color: Color(0xFF7A6E66))),
              ],
            ),
          ),
          // 通知鈴鐺
          GestureDetector(
            onTap: () {},
            child: const SvgIcon('assets/icons/ui/notification-bell.svg', size: 24, color: AppTheme.textPrimary),
          ),
        ],
      ),
    );
  }
}
```

#### 11c. 搜尋欄樣式更新

```dart
Container(
  margin: const EdgeInsets.symmetric(horizontal: 20),
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),         // 12 → 14
    border: Border.all(color: const Color(0xFFEDE8E1), width: 1.5),  // 對齊原型邊框色
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF2D2419).withValues(alpha: 0.06),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ],
  ),
  child: Row(
    children: [
      SvgIcon('assets/icons/ui/search.svg', size: 18, color: const Color(0xFFB8B0A8)),
      const SizedBox(width: 10),
      const Text('搜尋園所名稱或地址…', style: TextStyle(color: Color(0xFFB8B0A8), fontSize: 15)),
    ],
  ),
),
```

#### 11d. 區段標題行（新建 Widget）

```dart
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;
  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          GestureDetector(
            onTap: onViewAll,
            child: const Text('查看全部', style: TextStyle(fontSize: 14, color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }
}
```

#### 11e. 裁罰卡片樣式（修改 `PenaltyCard` 或新建首頁專用卡片）

原型首頁裁罰卡片結構：

| 元素 | 規格 |
|------|------|
| 外容器 | 白底、圓角 14px、左邊框 `3.5px solid #D94040`、陰影 `0 1px 5px rgba(45,36,25,.07)` |
| 第一行 | 園名（15px w600）+ 日期（12px `#7A6E66`，右對齊） |
| 第二行 | 裁罰類型 Badge（`#FEF0F0` 底 `#D94040` 字 圓角 6px）+ 金額（14px w600 `#D94040`）+ 縣市區（12px `#7A6E66`，右對齊） |

### 驗收清單

- [x] 首頁移除 AppBar，改用自定義 Header
- [x] 左側 Logo、標題、副標與右側通知鈴鐺對齊原型
- [x] 搜尋列為可點擊入口，樣式與文案對齊原型
- [x] 「最新裁罰紀錄」區塊標題與「查看全部」按鈕已對齊
- [x] 首頁裁罰卡片改為原型的 compact 版式
- [x] 卡片顯示園所名稱、日期、裁罰類型、金額與縣市區
- [x] 首頁支援下拉重新整理
- [x] 空狀態與錯誤狀態可正常顯示

---

## Task 12：搜尋頁原型對齊 ✅ 已完成

**完成日期：** 2026-06-10
**狀態：** ✅ 已完成

**原型：** `docs/assets/screens/03-search.html`
**檔案：** `lib/presentation/search/search_page.dart`

### 現況 vs 原型對照

| 項目 | 現況（Flutter） | 目標（原型） |
|------|----------------|------------|
| AppBar | Material `AppBar(title: '搜尋幼兒園')` | **無 AppBar**，改為自定義搜尋 Header（白底 + 底部 1px `#EDE8E1` 分隔） |
| 返回按鈕 | AppBar 自動生成 | 自定義 `back-btn`（24×24 SVG 箭頭，`stroke-width: 2.5`）在搜尋列左側 |
| 搜尋框 | `TypeAheadField` 在白色 Container 中 | 圓角 12px 搜尋框（bg: `#F5F2EE`），含搜尋 SVG 圖示 + 清除按鈕 |
| 篩選按鈕 | 自定義 `_FilterButton`（SVG filter icon + 數字） | 獨立圓角按鈕（`border: 1.5px solid #EDE8E1`，`border-radius: 10px`），套用後變橘底（`#FEF2EC`）+ **獨立 16px 圓形橘色 badge** |
| 篩選 Badge | 數字文字 `Text('$count')` 在按鈕內 | **獨立 16px 圓形**（`bg: #E8714A, color: white, border-radius: 50%, font-size: 10px, font-weight: 700`） |
| Chip 列 | 不存在 | 水平滑動 Chip 列（`overflow-x: auto`），含「全部類型」+「縣市」（動態更新）+「有裁罰紀錄」+ 4 個類型 Chip |
| 搜尋結果數量 | 不存在 | `共 847 間園所`（13px `#7A6E66`，padding: `8px 20px 4px`） |
| 搜尋結果卡片 | `PreschoolCard` Widget（已接近原型） | 確認使用 `PreschoolCard`，細微間距調整 |

### 具體修改項目

#### 12a. 移除 AppBar，改為自定義搜尋 Header

```dart
return Scaffold(
  backgroundColor: AppTheme.background,
  body: SafeArea(
    child: Column(
      children: [
        _SearchHeader(
          controller: _controller,
          onChanged: _onKeywordChanged,
          onFilter: _openFilter,
          activeFilterCount: activeCount,
          onBack: () => context.pop(),
        ),
        _ChipRow(filter: filter, onChipTap: _handleChipTap),
        _ResultsBar(count: resultCount),
        Expanded(child: _buildResults(resultsAsync, filter.isEmpty)),
      ],
    ),
  ),
);
```

#### 12b. 搜尋 Header 結構

```dart
class _SearchHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEDE8E1))),
      ),
      child: Row(
        children: [
          // 返回箭頭
          GestureDetector(
            onTap: onBack,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: SvgIcon('assets/icons/ui/back-arrow.svg', size: 24, color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(width: 10),
          // 搜尋框
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.inputBg,       // #F5F2EE
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  SvgIcon('assets/icons/tab/search.svg', size: 16, color: const Color(0xFFB8B0A8)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      decoration: const InputDecoration.collapsed(hintText: '搜尋園所名稱或地址'),
                      style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary),
                    ),
                  ),
                  if (controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () { controller.clear(); onChanged(''); },
                      child: SvgIcon('assets/icons/ui/close.svg', size: 16, color: const Color(0xFFB8B0A8)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // 篩選按鈕（帶獨立圓形 badge）
          _FilterBtnWithBadge(count: activeFilterCount, onTap: onFilter),
        ],
      ),
    );
  }
}
```

#### 12c. 篩選按鈕改為獨立圓形 Badge

```dart
class _FilterBtnWithBadge extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasFilter = count > 0;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: hasFilter ? const Color(0xFFFEF2EC) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasFilter ? AppTheme.primary : const Color(0xFFEDE8E1),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgIcon('assets/icons/ui/filter.svg', size: 14,
                  color: hasFilter ? AppTheme.primary : AppTheme.textPrimary),
                const SizedBox(width: 5),
                Text('篩選', style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500,
                  color: hasFilter ? AppTheme.primary : AppTheme.textPrimary,
                )),
              ],
            ),
          ),
          if (hasFilter)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,     // #E8714A
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text('$count', style: const TextStyle(
                  color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700,
                )),
              ),
            ),
        ],
      ),
    );
  }
}
```

#### 12d. Chip 列（新建 Widget）

原型 Chip 結構：水平可滾動列，含以下 Chip（按順序）：

| Chip | 預設狀態 | active 狀態 |
|------|---------|------------|
| 全部類型 | 白底、1.5px `#EDE8E1` 邊框 | `#FEF2EC` 底、`#E8714A` 邊框+字色 |
| 縣市（動態文字） | 同上 | 同上 + 文字顯示「新北市」或「新北市 · 板橋區」或「新北市 · 3個區」 |
| 有裁罰紀錄 | 同上 | 同上 |
| 公立 / 非營利 / 準公共 / 私立 | 同上 | 同上 |

```dart
SizedBox(
  height: 44,
  child: ListView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    children: [
      _Chip(label: '全部類型', active: noFilterActive, icon: filterIcon, onTap: () => clearAll()),
      const SizedBox(width: 8),
      _Chip(label: cityLabel, active: filter.city.isNotEmpty, icon: locationIcon, onTap: ...),
      const SizedBox(width: 8),
      _Chip(label: '有裁罰紀錄', active: filter.penaltyOnly, onTap: ...),
      ...typeChips,
    ],
  ),
),
```

Chip 樣式：

```dart
Container(
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
  decoration: BoxDecoration(
    color: active ? const Color(0xFFFEF2EC) : Colors.white,
    borderRadius: BorderRadius.circular(100),
    border: Border.all(
      color: active ? AppTheme.primary : const Color(0xFFEDE8E1),
      width: 1.5,
    ),
  ),
  child: Text(label, style: TextStyle(
    fontSize: 13, fontWeight: active ? FontWeight.w500 : FontWeight.w400,
    color: active ? AppTheme.primary : AppTheme.textPrimary,
  )),
)
```

#### 12e. 搜尋結果數量列

```dart
Padding(
  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
  child: Text('共 $count 間園所', style: const TextStyle(fontSize: 13, color: Color(0xFF7A6E66))),
),
```

### 驗收清單

- [x] 移除 AppBar，改為自定義搜尋 Header（白底 + 底部 1px `#EDE8E0` 分隔）
- [x] 返回按鈕（back-arrow.svg 24px）在搜尋框左側
- [x] 搜尋框：`#F5F2EE` 背景、圓角 12px、search SVG 圖示 + 清除 X 按鈕
- [x] 篩選按鈕：白底 + `1.5px solid #EDE8E0`、filter SVG + 「篩選」文字
- [x] 篩選啟動狀態：`#FEF2EC` 底 + `#E8714A` 邊框+文字色 + 圓形橘色 badge（數字）
- [x] Chip 列（水平滑動）：全部類型 / 縣市（僅選取時顯示）/ 有裁罰紀錄 / 公立 / 非營利 / 準公共 / 私立
- [x] Chip active 狀態：`#FEF2EC` 底 + `#E8714A` 邊框+字色
- [x] 「全部類型」Chip 清除所有 city/type/penalty 篩選
- [x] 縣市 Chip 點擊清除 city 篩選
- [x] 類型 Chip 個別 toggle（新增 `toggleType` 方法）
- [x] 搜尋結果數量列「共 N 間園所」（有結果時顯示）
- [x] `AppTheme.primaryBg` 新增為 `#FEF2EC` 色票
- [x] `flutter analyze` 0 warnings/errors

#### Bug Fixes（2026-06-10）

- [x] **返回按鈕無反應**：`home_page.dart` 將 `context.go('/search')` 改為 `context.push('/search')`，保留路由堆疊使 `context.pop()` 可正常返回
- [x] **預設空白畫面**：`searchResultsProvider` 移除 `if (filter.isEmpty) return []` 守衛，進入搜尋頁即發送 API 請求顯示全部園所
- [x] **「有裁罰紀錄」排序**：`preschool_remote_datasource.dart` 改為 `hasPenalty == true ? 'penalty_count.desc,name' : 'name'`，裁罰多的排前面
- [x] **無限捲動分頁**：完整改寫為 `ConsumerStatefulWidget`，使用 `_accumulated` 累積列表、`ref.listen` 監聽結果、`ScrollController` 底部 300px 閾值觸發 `nextPage()`；`page == 0` 時取代、`page > 0` 時追加
- [x] **「全部類型」Chip 誤清縣市**：`isActive` 邏輯改為 `filter.types.isEmpty && !filter.hasPenalty`（不再含 `city.isEmpty`）；點擊時保留 `city` 與 `district`，僅清除 `types` 與 `penaltyOnly`

---

## Task 13：詳細頁原型對齊 ✅ 已完成（2026-06-10）

**原型：** `docs/assets/screens/04-detail.html`
**檔案：** `lib/presentation/detail/detail_page.dart`

### 現況 vs 原型對照

| 項目 | 現況（Flutter） | 目標（原型） |
|------|----------------|------------|
| 背景色 | `AppTheme.background`（`#FAF7F0`） | **`#F2EFE8`**（偏灰，與首頁區隔） |
| AppBar | Material `AppBar(title: preschoolName)` | 白底自定義 AppBar：返回箭頭（左）+ 「園所詳情」（中）+ 編輯按鈕（右，橘色鉛筆 SVG） |
| 園名卡片 | `Card` 內嵌 TypeTag + 名稱 + info rows | **獨立 Header Card**：園名 20px w700 + 右側裁罰膠囊 Badge（圓角 100px，`#D94040` 底白字，含星星 SVG + 「2 筆裁罰」）+ TypeTag 在名稱下方 |
| 基本資訊區塊 | `_Row` Widget 用 Material Icons | **帶圖示背景的區塊標題**：`sec-icon` 32×32 圓角 8px 帶色背景 + 16px SVG 圖示 + 標題 |
| 基本資訊圖示 | `Icons.location_on_outlined` 等 16px 裸圖示 | **32×32 容器**（`border-radius: 8px`，bg: `#FEF2E6`，內嵌 16px SVG 定位 Pin stroke `#E88830`） |
| 資訊行標籤寬度 | 64px | **72px** |
| 收費區塊 | 不存在 | **可折疊區塊**：綠色圖示背景（`#EBF8EF`）+ 標題「收費資訊」+ 展開/收合箭頭 |
| 收費年度切換 | 不存在 | `fee-year-tab`：「113 學年度」/「112 學年度」Tab 按鈕（active: `#FEF2EC` 底 `#E8714A` 字） |
| 收費表格 | 不存在 | 費目列表（學費/雜費/午餐費/活動費）× 半日班/全日班 雙欄顯示 |
| 裁罰區塊標題 | `Icons.warning_amber_rounded` + 文字 | **紅色圖示背景**（`#FEF0F0`，32×32 圓角 8px）+ 三角警告 SVG + 「裁罰紀錄」紅字 + 右側計數 Badge（`#FEF0F0` 底 `#D94040` 字 圓角 8px） |
| 裁罰卡片 | 白底 + `error.withAlpha(0.2)` 邊框 | **Timeline 式**：左側時間軸（`#EDE8E1` 2px 線 + `#D94040` 10px 圓點）+ 卡片（`#FFFAFA` 底 + `#FAE0E0` 1px 邊框 圓角 12px） |
| 裁罰卡片結構 | 日期 + 金額 + 類型 + 法源 + 描述 | 頂行：日期（12px `#7A6E66`）+ 類型 Badge（`#FEF0F0` 底 `#D94040` 字）<br>金額：16px w700 `#D94040`<br>法源：12px `#7A6E66`<br>描述：13px `#4A4040`<br>查看原始裁罰公文連結（`#E8714A`） |
| 頁尾 | 單行文字 11px | **圓角 12px 灰色區塊**（`#F5F2EE` 底，`padding: 12px 14px`，12px `#7A6E66`，含換行） |

### 具體修改項目

#### 13a. 背景色修改

```dart
return Scaffold(
  backgroundColor: const Color(0xFFF2EFE8),  // 詳情頁專用背景
  ...
);
```

#### 13b. 園名 Header Card（新建 Widget）

```dart
Container(
  margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [BoxShadow(color: const Color(0xFF2D2419).withValues(alpha: 0.07), blurRadius: 5, offset: const Offset(0, 1))],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(preschool.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          ),
          if (penaltyCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.penaltyRed,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 星星 SVG
                  const Icon(Icons.star, size: 12, color: Colors.white),
                  const SizedBox(width: 4),
                  Text('$penaltyCount 筆裁罰', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      if (preschool.type != null) TypeTag(type: preschool.type!),
    ],
  ),
),
```

#### 13c. 區塊標題（帶彩色圖示背景 Widget）

```dart
class _SectionTitle extends StatelessWidget {
  final Color iconBg;
  final Widget icon;
  final String title;
  final Color? titleColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(child: icon),
        ),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: titleColor ?? AppTheme.textPrimary)),
        if (trailing != null) ...[const Spacer(), trailing!],
      ],
    );
  }
}
```

使用方式：

```dart
// 基本資訊
_SectionTitle(
  iconBg: const Color(0xFFFEF2E6),
  icon: SvgIcon('assets/icons/ui/location-pin.svg', size: 16, color: const Color(0xFFE88830)),
  title: '基本資訊',
),

// 收費資訊
_SectionTitle(
  iconBg: const Color(0xFFEBF8EF),
  icon: const Icon(Icons.credit_card, size: 16, color: Color(0xFF3BAF6A)),
  title: '收費資訊',
  trailing: _ToggleButton(open: feeOpen, onTap: toggleFee),
),

// 裁罰紀錄
_SectionTitle(
  iconBg: const Color(0xFFFEF0F0),
  icon: const Icon(Icons.warning_amber, size: 16, color: Color(0xFFD94040)),
  title: '裁罰紀錄',
  titleColor: const Color(0xFFD94040),
  trailing: Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFFEF0F0),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text('共 $count 筆', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFD94040))),
  ),
),
```

#### 13d. 收費區塊（新建 Widget）

```dart
class _FeeSection extends StatefulWidget { ... }

class _FeeSectionState extends State<_FeeSection> {
  bool _expanded = true;
  int _yearIndex = 0;   // 0 = 113 學年度, 1 = 112 學年度

  @override
  Widget build(BuildContext context) {
    return _SecCard(
      children: [
        _SectionTitle(
          iconBg: const Color(0xFFEBF8EF),
          icon: ...,
          title: '收費資訊',
          trailing: _ToggleArrow(open: _expanded, onTap: () => setState(() => _expanded = !_expanded)),
        ),
        AnimatedCrossFade(
          firstChild: Column(
            children: [
              // 年度 Tab
              Row(
                children: [
                  _FeeTab(label: '113 學年度', active: _yearIndex == 0, onTap: () => setState(() => _yearIndex = 0)),
                  const SizedBox(width: 6),
                  _FeeTab(label: '112 學年度', active: _yearIndex == 1, onTap: () => setState(() => _yearIndex = 1)),
                ],
              ),
              // 表頭
              _FeeHeader(),     // 半日班 | 全日班
              // 費目列表
              _FeeRow(label: '學費', halfDay: '2,500 元', fullDay: '3,200 元'),
              _FeeRow(label: '雜費', halfDay: '800 元', fullDay: '1,000 元'),
              _FeeRow(label: '午餐費', halfDay: '—', fullDay: '900 元'),
              _FeeRow(label: '活動費', halfDay: '300 元', fullDay: '300 元'),
            ],
          ),
          secondChild: const SizedBox.shrink(),
          crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 300),
        ),
      ],
    );
  }
}
```

年度 Tab 樣式：

```dart
Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
  decoration: BoxDecoration(
    color: active ? const Color(0xFFFEF2EC) : AppTheme.inputBg,
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(label, style: TextStyle(
    fontSize: 12, fontWeight: active ? FontWeight.w500 : FontWeight.w400,
    color: active ? AppTheme.primary : const Color(0xFF7A6E66),
  )),
)
```

#### 13e. 裁罰 Timeline（改造 `_PenaltyDetailCard`）

```dart
class _PenaltyTimeline extends StatelessWidget {
  final List<Penalty> penalties;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Stack(
        children: [
          // 左側時間軸線
          Positioned(
            left: 6, top: 6, bottom: 6,
            child: Container(width: 2, color: const Color(0xFFEDE8E1)),
          ),
          // 各裁罰項目
          Column(
            children: penalties.asMap().entries.map((e) {
              final penalty = e.value;
              final isLast = e.key == penalties.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 圓點
                    Container(
                      width: 10, height: 10,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.penaltyRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [BoxShadow(color: const Color(0xFFEDE8E1), spreadRadius: 2)],
                      ),
                    ),
                    const SizedBox(width: 14),
                    // 卡片
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFAFA),
                          border: Border.all(color: const Color(0xFFFAE0E0)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 頂行：日期 + 類型 badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(penalty.penaltyDate, style: const TextStyle(fontSize: 12, color: Color(0xFF7A6E66))),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF0F0),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(penalty.penaltyType, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFFD94040))),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            // 金額
                            Text(_formatAmount(penalty), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFD94040))),
                            const SizedBox(height: 4),
                            // 法源
                            if (penalty.violationLaw != null)
                              Text(penalty.violationLaw!, style: const TextStyle(fontSize: 12, color: Color(0xFF7A6E66), height: 1.5)),
                            // 描述
                            if (penalty.description != null) ...[
                              const SizedBox(height: 5),
                              Text(penalty.description!, style: const TextStyle(fontSize: 13, color: Color(0xFF4A4040), height: 1.5)),
                            ],
                            // 原始公文連結
                            if (penalty.sourceUrl != null) ...[
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => launchUrl(Uri.parse(penalty.sourceUrl!)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('查看原始裁罰公文', style: TextStyle(fontSize: 12, color: AppTheme.primary)),
                                    const SizedBox(width: 4),
                                    SvgIcon('assets/icons/ui/chevron-right.svg', size: 12, color: AppTheme.primary),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
```

### 驗收清單

- [x] 移除 Material `AppBar`，改為白底自定義 AppBar：back-arrow.svg（左）+ 「園所詳情」居中 + `Icons.edit_outlined` 橘色（右）
- [x] 背景色改為 `AppTheme.detailBackground`（`#F2EFE8`）
- [x] 園名 Header Card：白底圓角 16px 卡片 + 名稱 20px w700 + 裁罰膠囊 Badge（`penaltyRed` 底白字 `Icons.star_rounded` 13px）+ TypeTag
- [x] 基本資訊卡片：`_SectionCard` 通用容器（32×32 圓角 8px 帶色圖示背景 + 標題）
- [x] 基本資訊圖示：`AppTheme.semiPublicBg` 底 + `location-pin.svg`（`AppTheme.infoIconStroke` `#E88830`）
- [x] 資訊行標籤寬度調整為 72px（原 64px）
- [x] 電話欄位可點擊撥打（`tel:` URI）
- [x] 負責人欄位：`Preschool` entity 新增 `principal: String?` → `PreschoolModel.fromJson` 映射 `json['principal']` → `_select` 加入 `principal`；有值時顯示於基本資訊列
- [x] 核定人數欄位：永遠顯示此列，`capacity` 為 null 時顯示 `—`（原為條件顯示）
- [x] 裁罰區塊標題：`penaltyLightBg` 底圖示 + `warning.svg` + 「裁罰紀錄」紅字 + 右側「共 N 筆」Badge
- [x] 裁罰 Timeline：`IntrinsicHeight` + 移除 `isLast` 判斷，所有圓點（含最後一筆／單筆）下方均顯示 2px 縱線；底部間距固定 14px
- [x] 裁罰卡片：`penaltyCardBg`（`#FFFAFA`）底 + `penaltyCardBorder`（`#FAE0E0`）1px 邊框 圓角 12px
- [x] 裁罰卡片結構：日期 + 類型 Badge（顯示案號完整文號）/ 金額 16px w700 / 法源 / 描述（`penaltyDescText` `#4A4040`）/ 查看公文連結
- [x] 頁尾：`AppTheme.inputBg` 底圓角 12px 區塊 + 多行文字
- [x] 收費區塊：✅ 已完成（2026-06-26，見 Task 18）
- [x] 新增 AppTheme 色票：`detailBackground`、`penaltyLightBg`、`penaltyCardBorder`、`penaltyCardBg`、`penaltyDescText`、`infoIconStroke`
- [x] `flutter analyze` 0 warnings/errors

---

## Task 14：裁罰專區原型對齊 ✅ 已完成（2026-06-10）

**原型：** `docs/assets/screens/06-penalties.html`
**檔案：** `lib/presentation/penalties/penalty_list_page.dart`

### 現況 vs 原型對照

| 項目 | 現況（Flutter） | 目標（原型） |
|------|----------------|------------|
| 背景色 | 預設白底 | **`#F4F1EC`** |
| AppBar | Material `AppBar(title: '裁罰專區')` | **無 AppBar**，改為白底自定義 Header：左「裁罰紀錄」20px w700 + 右「篩選地區」按鈕 |
| 已套用篩選 Chip | 不存在 | 水平滾動 Chip 列：「全台」（紅底 `#FEF0F0` / `#D94040` 字 + ×）+「2026 年」（藍底 `#EBF1FC` / `#3570C4` 字 + ×） |
| 統計橫幅 | 不存在 | **淡紅底統計列**（`#FFFAFA` bg + `#FAE0E0` 底邊）3 欄：總筆數 1,511 / 受罰園所 919 / 縣市 22（數字 18px w700 `#D94040`，標籤 11px `#7A6E66`） |
| 月份分隔線 | 不存在 | `2026 年 5 月` / `2026 年 4 月`（12px w500 `#7A6E66` + 右側 1px `#EDE8E1` 分隔線） |
| 裁罰卡片 | 使用 `PenaltyCard` Widget | 自定義卡片：白底 14px 圓角 + **左邊框 3.5px solid `#D94040`** + 陰影 + 結構如下 |
| 裁罰卡片結構（詳細） | PenaltyCard 簡單列表 | 頂行：園名 15px w600 + 裁罰類型 Badge（右對齊，`#FEF0F0` 底 `#D94040` 字 圓角 6px）<br>中行：金額 15px w700 `#D94040` + 日期 12px `#7A6E66`<br>法源：12px `#7A6E66`<br>縣市區：12px `#B8B0A8` + 定位 Pin SVG |
| 頁面結構 | 單純 `ListView.builder` | Header + 篩選 Chip 列 + 統計列 + **按月分組**的裁罰卡片列表 |

### 具體修改項目

#### 14a. 背景色 + 移除 AppBar

```dart
return Scaffold(
  backgroundColor: const Color(0xFFF4F1EC),
  body: SafeArea(
    child: Column(
      children: [
        _PenaltyHeader(onFilter: _toggleFilter),
        _ActiveFilterChips(filters: activeFilters, onRemove: _removeFilter),
        _StatsBar(total: 1511, schools: 919, cities: 22),
        Expanded(child: _GroupedPenaltyList(penalties: list)),
      ],
    ),
  ),
);
```

#### 14b. 自定義 Header

```dart
Container(
  color: Colors.white,
  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
  child: Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('裁罰紀錄', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          GestureDetector(
            onTap: onFilter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppTheme.inputBg,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgIcon('assets/icons/ui/filter.svg', size: 14, color: AppTheme.textPrimary),
                  const SizedBox(width: 6),
                  const Text('篩選地區', style: TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ],
  ),
),
```

#### 14c. 已套用篩選 Chip 列

```dart
SizedBox(
  height: 44,
  child: ListView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    children: [
      _FilterChip(
        label: '全台',
        bgColor: const Color(0xFFFEF0F0),
        borderColor: const Color(0xFFFAD0D0),
        textColor: const Color(0xFFD94040),
        onRemove: () => removeFilter('region'),
      ),
      const SizedBox(width: 8),
      _FilterChip(
        label: '2026 年',
        bgColor: const Color(0xFFEBF1FC),
        borderColor: const Color(0xFFC0D0F0),
        textColor: const Color(0xFF3570C4),
        onRemove: () => removeFilter('year'),
      ),
    ],
  ),
),
```

FilterChip Widget：

```dart
Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
  decoration: BoxDecoration(
    color: bgColor,
    border: Border.all(color: borderColor, width: 1.5),
    borderRadius: BorderRadius.circular(100),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textColor)),
      const SizedBox(width: 5),
      GestureDetector(
        onTap: onRemove,
        child: Text('×', style: TextStyle(fontSize: 14, color: textColor)),
      ),
    ],
  ),
)
```

#### 14d. 統計橫幅（新建 Widget）

```dart
class _StatsBar extends StatelessWidget {
  final int total;
  final int schools;
  final int cities;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFAFA),
        border: Border(bottom: BorderSide(color: Color(0xFFFAE0E0))),
      ),
      child: Row(
        children: [
          _StatItem(value: _fmt(total), label: '總筆數'),
          const SizedBox(width: 24),
          _StatItem(value: _fmt(schools), label: '受罰園所'),
          const SizedBox(width: 24),
          _StatItem(value: '$cities', label: '縣市'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFFD94040))),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF7A6E66))),
      ],
    );
  }
}
```

#### 14e. 月份日期分隔線

```dart
Padding(
  padding: const EdgeInsets.fromLTRB(4, 6, 0, 6),
  child: Row(
    children: [
      Text(monthLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF7A6E66))),
      const SizedBox(width: 6),
      Expanded(child: Container(height: 1, color: const Color(0xFFEDE8E1))),
    ],
  ),
),
```

#### 14f. 裁罰卡片（重構為專區專用樣式）

```dart
Container(
  margin: const EdgeInsets.only(bottom: 10),
  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: const Border(left: BorderSide(color: Color(0xFFD94040), width: 3.5)),
    boxShadow: [BoxShadow(color: const Color(0xFF2D2419).withValues(alpha: 0.07), blurRadius: 5, offset: const Offset(0, 1))],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // 頂行：園名 + 類型 badge
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(schoolName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary, height: 1.4))),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFFFEF0F0), borderRadius: BorderRadius.circular(6)),
            child: Text(penaltyType, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFD94040))),
          ),
        ],
      ),
      const SizedBox(height: 6),
      // 中行：金額 + 日期
      Row(
        children: [
          Text(amount, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFFD94040))),
          const SizedBox(width: 10),
          Text(date, style: const TextStyle(fontSize: 12, color: Color(0xFF7A6E66))),
        ],
      ),
      const SizedBox(height: 5),
      // 法源
      Text(violationLaw, style: const TextStyle(fontSize: 12, color: Color(0xFF7A6E66), height: 1.5)),
      const SizedBox(height: 4),
      // 縣市區
      Row(
        children: [
          SvgIcon('assets/icons/ui/location-pin.svg', size: 10, color: const Color(0xFFB8B0A8)),
          const SizedBox(width: 4),
          Text(location, style: const TextStyle(fontSize: 12, color: Color(0xFFB8B0A8))),
        ],
      ),
    ],
  ),
),
```

#### 14g. 按月分組邏輯

```dart
// 在 Provider 或 Widget 層將 penalties 按月分組
Map<String, List<Penalty>> groupByMonth(List<Penalty> list) {
  final map = <String, List<Penalty>>{};
  for (final p in list) {
    final date = DateTime.parse(p.penaltyDate);
    final key = '${date.year} 年 ${date.month} 月';
    map.putIfAbsent(key, () => []).add(p);
  }
  return map;
}

// ListView 中交錯渲染分隔線 + 卡片
Widget _GroupedPenaltyList(List<Penalty> penalties) {
  final groups = groupByMonth(penalties);
  final items = <Widget>[];
  groups.forEach((month, list) {
    items.add(_DateDivider(label: month));
    items.addAll(list.map((p) => _PenaltyRecordCard(penalty: p)));
  });
  return ListView(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    children: items,
  );
}
```

### 驗收清單

- [x] 移除 Material `AppBar`，改為白底自定義 Header：「裁罰紀錄」20px w700 + 「篩選地區」膠囊按鈕（`inputBg` 底）
- [x] 背景色改為 `AppTheme.penaltyListBackground`（`#F4F1EC`）
- [x] 統計橫幅：`penaltyCardBg` 底 + `penaltyCardBorder` 底邊 + 3 欄（載入筆數／受罰園所／縣市），數字 18px w700 `penaltyRed`；資料載入後才顯示
- [x] 按月分組：`_groupByMonth()` 解析 `penaltyDate` 產生「YYYY 年 M 月」標籤
- [x] 月份分隔線：12px w500 textSecondary + 右側 `AppTheme.border` 橫線
- [x] 裁罰記錄卡片：白底 14px 圓角 + 左側 3.5px `penaltyRed` 色條（`ClipRRect` + `IntrinsicHeight` 實現全高延伸）+ 陰影
- [x] 卡片頂行：園名 15px w600 + 類型 Badge（`penaltyLightBg` 底 `penaltyRed` 字 6px 圓角，顯示推導類型「罰鍰/減招/停招…」）
- [x] 卡片中行：金額 15px w700 `penaltyRed` + 日期 12px textSecondary
- [x] 卡片法源：12px textSecondary，截斷 2 行
- [x] 卡片定位：10px location-pin SVG（`hintText` 色）+ 縣市區文字
- [x] 點擊卡片導航至 `/preschool/:id`
- [x] 下拉刷新（`RefreshIndicator`，`penaltyRed`）
- [x] **無限捲動分頁**：`ConsumerStatefulWidget` + `penaltyListPageProvider`（`StateProvider<int>`）+ `penaltyListProvider`（帶 `offset: page * 20`）；`ref.listen` 累積結果，`ScrollController` 底部 300px 閾值觸發 `nextPage`
- [x] **資料層**：`IPenaltyRepository.getLatest` / `PenaltyRepositoryImpl` / `PenaltyRemoteDataSource.getLatest` 新增 `offset` 參數
- [x] 類型 Badge：套用 `_displayPenaltyType()` 邏輯（與首頁 `PenaltyCard` 一致），從 description / penaltyType / violationLaw 推導「罰鍰」「減招」「停招」「廢止」「撤銷」「警告」；否則顯示「裁罰」
- [x] 新增 AppTheme 色票：`penaltyListBackground`（`#F4F1EC`）、`hintText`（`#B8B0A8`）
- [x] 篩選地區按鈕：**暫未實作功能**（原型尚無設計稿，UI 佔位）
- [x] `flutter analyze` 0 warnings/errors

#### Bug Fixes（2026-06-10）

- [x] **首頁 PenaltyCard 左側紅色條**：`penalty_card.dart` compact 模式重構為 `ClipRRect` + `IntrinsicHeight` + `Container(width: 3.5, color: penaltyRed)` 結構，與裁罰專區卡片視覺一致；移除原本 `Border.all(#EDE8E1)` 外框；Badge 底色統一改用 `AppTheme.penaltyLightBg`

---

## Task 15：地圖 Marker 語義化顏色 ✅ 已完成

**完成日期：** 2026-06-09
**狀態：** ✅ 已完成

**原型：** `docs/assets/screens/05-map.html`（已更新）
**檔案：** `lib/presentation/map/map_page.dart`

### 背景

原地圖 Marker 只區分「有/無裁罰」（橘 vs 紅）兩種色。使用者掃視地圖無法辨別幼兒園類型。
新設計改為「類型色 + 裁罰 badge」雙層語義，讓一個 Marker 同時傳達類型與風險。

### SVG 資源（已建立）

| 檔案 | 顏色 | 說明 |
|------|------|------|
| `assets/icons/map/marker-public.svg` | `#3BAF6A` 綠 | 公立幼兒園 Pin |
| `assets/icons/map/marker-nonprofit.svg` | `#4A82D9` 藍 | 非營利幼兒園 Pin |
| `assets/icons/map/marker-semi-public.svg` | `#E88830` 橘 | 準公共幼兒園 Pin |
| `assets/icons/map/marker-private.svg` | `#9B72D9` 紫 | 私立幼兒園 Pin |

`pubspec.yaml` 已新增 `assets/icons/map/` 路徑。

### 色彩語義規則

```
類型顏色（底色）：
  公立   → #3BAF6A（綠）
  非營利 → #4A82D9（藍）
  準公共 → #E88830（橘）
  私立   → #9B72D9（紫）
  類型未知 → AppTheme.primary（#E8714A）

裁罰疊加：
  hasPenalty = true → 右上角顯示 `#D94040` 紅色數字 badge（裁罰次數）
  hasPenalty = false → 不顯示 badge
```

### 現況 vs 目標對照

| 項目 | 現況（Task 8/9） | 目標 |
|------|----------------|------|
| Marker 底色 | `hasPenalty ? penaltyRed : primary`（2 種色） | 依幼兒園類型（4 種色 + 未知 fallback） |
| Marker 形狀 | 圓形 + 中心白點 | 使用對應類型 SVG Pin 圖形（含尖端箭頭） |
| 裁罰疊加方式 | Marker 整個變紅色 | 保留類型色底，右上角另加紅色數字 badge |
| 圖示 | Material `Icons.school` | SVG asset（`marker-{type}.svg`） |
| 地圖圖例 | 不存在 | 左下角圖例（4 種顏色 + 裁罰紅說明） |

### 具體修改

#### 15a. 類型 → 顏色對照 Helper

```dart
String _markerAsset(String? type) {
  switch (type) {
    case '公立':
      return 'assets/icons/map/marker-public.svg';
    case '非營利':
      return 'assets/icons/map/marker-nonprofit.svg';
    case '準公共':
      return 'assets/icons/map/marker-semi-public.svg';
    case '私立':
      return 'assets/icons/map/marker-private.svg';
    default:
      return 'assets/icons/map/marker-public.svg';
  }
}
```

#### 15b. 更新 `_MarkerIcon` Widget

```dart
class _MarkerIcon extends StatelessWidget {
  final String? type;
  final bool hasPenalty;
  final int penaltyCount;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final asset = _MapMarkerAssets.assetForType(type);
    final tint = _MapMarkerAssets.tintForType(type);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (isSelected)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _MapMarkerAssets.colorForType(type).withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
          ),
        AnimatedScale(
          scale: isSelected ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: SvgIcon(
            asset,
            size: 40,
            color: tint,
          ),
        ),
        if (hasPenalty)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppTheme.penaltyRed,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
                ],
              ),
              child: Center(
                child: Text(
                  '$penaltyCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
```

#### 15c. `_buildMarkers` 調用更新

```dart
Marker(
  point: LatLng(p.latitude!, p.longitude!),
  width: isSelected ? 58 : 48,
  height: isSelected ? 58 : 48,
  child: GestureDetector(
    onTap: () => setState(() => _selected = p),
    child: _MarkerIcon(
      type: p.type,
      hasPenalty: p.hasPenalty,
      penaltyCount: p.penaltyCount,
      isSelected: isSelected,
    ),
  ),
)
```

> **注意**：目前是 `flutter_map` 的 `MarkerLayer`，直接用 Widget marker，因此不需要 `BitmapDescriptor`。

#### 15d. 地圖圖例 Widget（新建，置於左下角）

```dart
Widget _buildLegend() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppTheme.border),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF2D2419).withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '圖例',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _LegendItem(label: '公立', color: const Color(0xFF3BAF6A)),
            _LegendItem(label: '非營利', color: const Color(0xFF4A82D9)),
            _LegendItem(label: '準公共', color: const Color(0xFFE88830)),
            _LegendItem(label: '私立', color: const Color(0xFF9B72D9)),
            _LegendItem(label: '裁罰', color: AppTheme.penaltyRed, isPenalty: true),
          ],
        ),
      ],
    ),
  );
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;
  final bool isPenalty;

  const _LegendItem({
    required this.label,
    required this.color,
    this.isPenalty = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: isPenalty ? Colors.white : Colors.transparent,
              width: isPenalty ? 1 : 0,
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
            ],
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
```

### 驗收清單

- [x] 公立幼兒園 Marker 顯示綠色（`#3BAF6A`）
- [x] 非營利幼兒園 Marker 顯示藍色（`#4A82D9`）
- [x] 準公共幼兒園 Marker 顯示橘色（`#E88830`）
- [x] 私立幼兒園 Marker 顯示紫色（`#9B72D9`）
- [x] 有裁罰的 Marker 保留類型色，右上角另加紅色數字 badge
- [x] 無裁罰的 Marker 不出現任何 badge
- [x] 地圖左下角顯示圖例，5 項說明（4 種類型 + 裁罰）
- [x] 類型篩選 Chip 的點選過濾仍正常運作
- [x] 無 type 資料的 Marker fallback 不崩潰

---

## Task 9：地圖頁原型對齊 ✅

**檔案：** `lib/presentation/map/map_page.dart`

### 現況 vs 原型對照（docs/assets/screens/05-map.html）

| 項目 | 原型 | 現況（Task 8 後） |
|------|------|-----------------|
| 佈局 | 全螢幕，無 AppBar | 有白色 AppBar |
| Filter Chip | 水平滑動，含「全部」+「有裁罰」共 6 個，毛玻璃 | Wrap 4 個，無毛玻璃 |
| Marker | 圓形 + 中心白點，裁罰顯示次數 badge | 圓形 + school icon |
| 定位按鈕 | 地圖右側浮動圓角方形，主色圖示 | AppBar 右側 IconButton |
| 摘要卡片 | 拖曳把手 + 距離 + 右側 CTA | 無把手、無距離、按鈕置底 |

---

## Task 16：搜尋頁 FilterBottomSheet 視覺對齊原型

**狀態：** ✅ 完成（2026-06-10）
**優先級：** High
**原型：** `docs/assets/screens/03-search.html`
**檔案：** `lib/presentation/search/filter_bottom_sheet.dart`

### 背景

Task 5 / Task 7 已建立 `FilterBottomSheet` 骨架並接入 `SearchPage`，但視覺細節與原型落差明顯。原型中的 Bottom Sheet 有精確的色彩、圓角、間距、選中狀態和 iOS 風格 Toggle；目前 Flutter 實作為 Material 預設樣式，使用者視覺體驗差距大。

### 現況 vs 原型對照

| 項目 | 現況（Flutter） | 目標（原型） |
|------|----------------|------------|
| Sheet 圓角 | Material 預設 | **20px** 頂部圓角，handle bar 4×36px `#E0DAD4` |
| 縣市格子 | `Wrap` / `GridView` + 預設樣式 | **4 欄 Grid**，行距 7px，圓角 8px，背景 `#F5F2EE` |
| 縣市選中狀態 | Material `FilterChip` 選中色 | `#FEF2EC` 底 + `1.5px solid #E8714A` 邊框 + `#E8714A` 文字 |
| 行政區展開動畫 | 無動畫 / 瞬間顯示 | `AnimatedContainer max-height: 0 → 200px`（0.3s ease），初始隱藏 |
| 行政區 Chip | 預設樣式 | 圓角 100px，padding `5px 12px`，選中同縣市色 |
| 類型 Chip 顏色點 | 無彩色語義點 | 8px 圓形 color dot（公立綠 / 非營利藍 / 準公共橘 / 私立紫）+ 選中時邊框+背景換成各自品牌色 |
| 裁罰 Toggle | `SwitchListTile`（Material） | `#F5F2EE` 背景列（圓角 12px，padding 13×16px）+ iOS 風格 Toggle（44×26px，active `#E8714A`） |
| Section 標籤 | 一般文字 | 12px w600 `#7A6E66` 全大寫，`letter-spacing: 0.07em` |
| 分隔線 | Material `Divider` | `height: 1px`，顏色 `#F0EBE5`，margin `18px 20px 0` |
| Footer 按鈕 | `OutlinedButton` + `ElevatedButton` | **清除全部**：`flex:1`，`#F5F2EE` 底，圓角 12px，`#7A6E66` 字，15px w600；**套用篩選**：`flex:2`，`#E8714A` 底，圓角 12px，白字，15px w700 + 動態計數 Badge（`rgba(255,255,255,0.3)` 底） |

### 具體修改

#### 16a. Sheet 外框：圓角 + Handle

```dart
Container(
  decoration: const BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  child: Column(
    children: [
      _buildHandle(),    // 32px 高，中間 4×36px #E0DAD4 膠囊
      _buildHeader(),    // 「篩選條件」16px w700 + ✕ 關閉按鈕
      Expanded(child: ListView(...)),
      _buildFooter(),    // 清除 + 套用
    ],
  ),
)

Widget _buildHandle() => GestureDetector(
  onTap: () => Navigator.pop(context),
  child: SizedBox(
    height: 32,
    child: Center(
      child: Container(
        width: 36, height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFE0DAD4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  ),
);
```

#### 16b. 縣市 4 欄 Grid

```dart
// Section 標籤樣式（共用）
const TextStyle _sectionLabel = TextStyle(
  fontSize: 12, fontWeight: FontWeight.w600,
  color: Color(0xFF7A6E66), letterSpacing: 0.07 * 12,
);

// 縣市格子
GridView.count(
  crossAxisCount: 4,
  crossAxisSpacing: 7,
  mainAxisSpacing: 7,
  childAspectRatio: 2.2,   // 寬:高 ≈ 2.2:1，配合 padding
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  children: kCityDistricts.keys.map((city) {
    final selected = _draft.city == city;
    return GestureDetector(
      onTap: () => setState(() {
        _draft = _draft.copyWith(
          city: selected ? '' : city,
          districts: const [],
        );
      }),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFEF2EC) : const Color(0xFFF5F2EE),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFFE8714A) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          city,
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w500,
            color: selected ? const Color(0xFFE8714A) : const Color(0xFF2D2419),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }).toList(),
)
```

#### 16c. 行政區連動（AnimatedContainer 展開）

```dart
AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  curve: Curves.easeOut,
  height: _draft.city.isNotEmpty ? null : 0,  // null = 自適應高度
  clipBehavior: Clip.hardEdge,
  decoration: const BoxDecoration(),
  child: _draft.city.isNotEmpty
    ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text('行政區', style: _sectionLabel),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: (kCityDistricts[_draft.city] ?? []).map((dist) {
              final sel = _draft.districts.contains(dist);
              return GestureDetector(
                onTap: () => setState(() {
                  final list = List<String>.from(_draft.districts);
                  sel ? list.remove(dist) : list.add(dist);
                  _draft = _draft.copyWith(districts: list);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFFEF2EC) : const Color(0xFFF5F2EE),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: sel ? const Color(0xFFE8714A) : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    dist,
                    style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w500,
                      color: sel ? const Color(0xFFE8714A) : const Color(0xFF2D2419),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      )
    : const SizedBox.shrink(),
)
```

#### 16d. 類型 Chip（帶顏色點 + 各自品牌色）

每個 Chip 帶有 8px 圓形 color dot，選中時邊框 + 背景換成對應類型色。

```dart
// 型別色設定
const _typeColors = {
  '公立':   (bg: Color(0xFFEBF8EF), text: Color(0xFF2E9A5A), dot: Color(0xFF2E9A5A)),
  '非營利': (bg: Color(0xFFEBF1FC), text: Color(0xFF3570C4), dot: Color(0xFF3570C4)),
  '準公共': (bg: Color(0xFFFEF2E6), text: Color(0xFFC47020), dot: Color(0xFFC47020)),
  '私立':   (bg: Color(0xFFF3EDFB), text: Color(0xFF7C57C4), dot: Color(0xFF7C57C4)),
};

Wrap(
  spacing: 8,
  runSpacing: 8,
  children: _typeColors.entries.map((e) {
    final selected = _draft.types.contains(e.key);
    final colors = e.value;
    return GestureDetector(
      onTap: () => setState(() {
        final list = List<String>.from(_draft.types);
        selected ? list.remove(e.key) : list.add(e.key);
        _draft = _draft.copyWith(types: list);
      }),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
        decoration: BoxDecoration(
          color: selected ? colors.bg : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? colors.text : const Color(0xFFEDE8E1),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(color: colors.dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              e.key,
              style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500,
                color: selected ? colors.text : const Color(0xFF2D2419),
              ),
            ),
          ],
        ),
      ),
    );
  }).toList(),
)
```

#### 16e. 裁罰 Toggle（iOS 風格）

原型使用自定義 iOS toggle 行，**非** Material `SwitchListTile`：

```dart
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: const Color(0xFFF5F2EE),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('只看有裁罰紀錄',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF2D2419))),
            SizedBox(height: 2),
            Text('篩選近 3 年曾受裁罰的園所',
              style: TextStyle(fontSize: 12, color: Color(0xFF7A6E66))),
          ],
        ),
      ),
      // iOS 風格 Toggle
      GestureDetector(
        onTap: () => setState(() => _draft = _draft.copyWith(penaltyOnly: !_draft.penaltyOnly)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44, height: 26,
          decoration: BoxDecoration(
            color: _draft.penaltyOnly ? const Color(0xFFE8714A) : const Color(0xFFE0DAD4),
            borderRadius: BorderRadius.circular(13),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: _draft.penaltyOnly ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.all(2),
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 1))],
              ),
            ),
          ),
        ),
      ),
    ],
  ),
)
```

#### 16f. Footer 按鈕

```dart
Container(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
  decoration: const BoxDecoration(
    color: Colors.white,
    border: Border(top: BorderSide(color: Color(0xFFF0EBE5))),
  ),
  child: Row(
    children: [
      // 清除全部（flex 1）
      Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _draft = const SearchFilter()),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F2EE),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text('清除全部',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF7A6E66))),
          ),
        ),
      ),
      const SizedBox(width: 10),
      // 套用篩選（flex 2）
      Expanded(
        flex: 2,
        child: GestureDetector(
          onTap: () => Navigator.pop(context, _draft),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8714A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('套用篩選',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                if (_draft.activeCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text('${_draft.activeCount}',
                      style: const TextStyle(fontSize: 12, color: Colors.white)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ],
  ),
)
```

### 驗收清單

- [x] Sheet 頂部圓角 20px，Handle bar 4×36px `AppTheme.toggleInactive`（`#E0DAD4`）
- [x] Header：「篩選條件」16px w700 + ✕ 關閉按鈕（圓形 `AppTheme.inputBg` 背景）
- [x] 縣市 4 欄 GridView，`AppTheme.inputBg` 未選 / `AppTheme.primaryBg` + `AppTheme.primary` 邊框+字 已選
- [x] 選縣市後行政區以 `AnimatedSize` 展開（不閃現），使用 `AppTheme.primary` 橘色語義
- [x] 行政區 Chip 圓形圓角，選中狀態同縣市橘色語義
- [x] 類型 Chip 帶 8px 彩色語義點（AppTheme type color tokens）；選中時邊框+背景換成各自品牌色
- [x] 裁罰 Toggle 為 iOS 動畫風格（`AnimatedContainer` + `AnimatedAlign`，非 Material Switch）；active 色 `AppTheme.primary`
- [x] Section 標籤 `_sectionLabelStyle`（12px w600 `AppTheme.labelText`）；分隔線 `AppTheme.border`
- [x] Footer：清除 `AppTheme.inputBg` flex:1 / 套用 `AppTheme.primary` flex:2；套用 Badge 動態顯示 `_draft.activeCount`
- [x] `flutter analyze` 0 warnings/errors（2026-06-10）
- [x] `AppTheme` 新增 `labelText`（`#7A6E66`）、`toggleInactive`（`#E0DAD4`）兩個 token

---

## Task 17：裁罰專區篩選 Bottom Sheet

**狀態：** ✅ 完成（2026-06-10）
**優先級：** High
**原型：** `docs/assets/screens/06-penalties.html`
**檔案：** `lib/presentation/penalties/penalty_list_page.dart`（新建 `lib/presentation/penalties/penalty_filter_bottom_sheet.dart`）

### 背景

目前裁罰專區 Header 右側按鈕文字為「篩選地區」，功能**暫未實作**（Task 14 驗收清單最後一行）。原型設計中有年份篩選和地區篩選兩種維度，而現有的「篩選地區」按鈕語義不完整。

**決策：** 按鈕文字統一改為「篩選」，實作包含地區（縣市連動）+ 年份（近 3 年多選 Chip）兩個維度的 Bottom Sheet，與搜尋頁 FilterBottomSheet 視覺語言保持一致。

### 現況 vs 目標對照

| 項目 | 現況 | 目標 |
|------|------|------|
| 篩選按鈕文字 | 「篩選地區」 | **「篩選」**（語義更廣） |
| 篩選按鈕狀態 | 永遠無 active 樣式 | 有篩選條件時：`#F5F2EE` → `#FEF2EC` 底 + `#E8714A` 邊框+字 + 橘色數字 Badge |
| 地區篩選 | 不存在 | Bottom Sheet 縣市 4 欄 Grid + 行政區連動（同搜尋頁視覺語言） |
| 年份篩選 | 不存在（有年份 Chip 佔位，但無互動） | Bottom Sheet 內獨立 Section：「年份（可多選）」，提供近 3 年 Chip（如 2024 / 2025 / 2026），選中橘色高亮 |
| 已套用篩選 Chip | 靜態佔位（`全台` + `2026 年`） | **動態**：依實際篩選條件產生 Chip，每個 Chip 帶 × 可單獨移除；無篩選條件時行列不顯示 |
| 統計橫幅數字 | 靜態（1,511 / 919 / 22） | 未來接 API 後改為依篩選條件動態計算；目前仍顯示靜態值（標注 TODO） |

### 新建 PenaltyFilter 資料結構

```dart
// lib/presentation/penalties/penalty_filter.dart
class PenaltyFilter {
  final String city;
  final List<String> districts;
  final List<int> years;     // 例如 [2024, 2025]，空 = 全部年份

  const PenaltyFilter({
    this.city = '',
    this.districts = const [],
    this.years = const [],
  });

  PenaltyFilter copyWith({String? city, List<String>? districts, List<int>? years}) =>
    PenaltyFilter(
      city: city ?? this.city,
      districts: districts ?? this.districts,
      years: years ?? this.years,
    );

  bool get isEmpty => city.isEmpty && districts.isEmpty && years.isEmpty;

  int get activeCount =>
    (city.isNotEmpty ? 1 : 0) + districts.length + years.length;

  // 顯示用標籤列表（用於已套用 Chip）
  List<({String label, String key})> get activeLabels {
    final result = <({String label, String key})>[];
    if (city.isNotEmpty) {
      final label = districts.isEmpty
        ? city
        : districts.length == 1
          ? '$city · ${districts.first}'
          : '$city · ${districts.length} 個區';
      result.add((label: label, key: 'region'));
    }
    for (final year in years) {
      result.add((label: '$year 年', key: 'year_$year'));
    }
    return result;
  }
}
```

### 17a. 按鈕文字改為「篩選」+ Active 樣式

```dart
// _PenaltyHeader 中，將 Text('篩選地區') 改為 Text('篩選')
// 並加上 active 狀態判斷
final hasFilter = !filter.isEmpty;

GestureDetector(
  onTap: onFilter,
  child: Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: hasFilter ? const Color(0xFFFEF2EC) : AppTheme.inputBg,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: hasFilter ? const Color(0xFFE8714A) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon('assets/icons/ui/filter.svg', size: 14,
              color: hasFilter ? const Color(0xFFE8714A) : AppTheme.textPrimary),
            const SizedBox(width: 6),
            Text('篩選', style: TextStyle(
              fontSize: 13,
              color: hasFilter ? const Color(0xFFE8714A) : AppTheme.textPrimary,
              fontWeight: hasFilter ? FontWeight.w600 : FontWeight.w400,
            )),
          ],
        ),
      ),
      if (hasFilter)
        Positioned(
          top: -6, right: -6,
          child: Container(
            width: 16, height: 16,
            decoration: const BoxDecoration(
              color: Color(0xFFE8714A), shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text('${filter.activeCount}',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
        ),
    ],
  ),
)
```

### 17b. 已套用篩選 Chip 列（動態）

```dart
if (!_filter.isEmpty)
  SizedBox(
    height: 44,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      children: _filter.activeLabels.map((item) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _ActiveFilterChip(
          label: item.label,
          // 地區標籤：紅色系；年份標籤：藍色系
          bgColor: item.key == 'region'
            ? const Color(0xFFFEF0F0) : const Color(0xFFEBF1FC),
          borderColor: item.key == 'region'
            ? const Color(0xFFFAD0D0) : const Color(0xFFC0D0F0),
          textColor: item.key == 'region'
            ? const Color(0xFFD94040) : const Color(0xFF3570C4),
          onRemove: () => _removeFilter(item.key),
        ),
      )).toList(),
    ),
  ),
```

### 17c. PenaltyFilterBottomSheet（新建 Widget）

視覺語言和 `FilterBottomSheet`（Task 16）保持一致：相同的 Handle、Header、Section 標籤、分隔線、Footer 按鈕樣式。

```dart
class PenaltyFilterBottomSheet extends StatefulWidget {
  final PenaltyFilter initialFilter;

  static Future<PenaltyFilter?> show(BuildContext context, PenaltyFilter current) {
    return showModalBottomSheet<PenaltyFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PenaltyFilterBottomSheet(initialFilter: current),
    );
  }

  @override
  State<PenaltyFilterBottomSheet> createState() => _PenaltyFilterBottomSheetState();
}

class _PenaltyFilterBottomSheetState extends State<PenaltyFilterBottomSheet> {
  late PenaltyFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildHandle(),
            _buildHeader(),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  _buildRegionSection(),   // 縣市 4 欄 Grid + 行政區連動
                  const Divider(height: 1, color: Color(0xFFF0EBE5),
                    indent: 20, endIndent: 20),
                  _buildYearSection(),     // 年份多選 Chip
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // 地區 Section（與 Task 16 相同結構，共用視覺規格）
  Widget _buildRegionSection() { /* 同 Task 16：16b 縣市 Grid + 16c 行政區連動 */ }

  // 年份 Section
  Widget _buildYearSection() {
    final currentYear = DateTime.now().year;
    final years = [currentYear, currentYear - 1, currentYear - 2]; // 近 3 年

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('年份（可多選）', style: _sectionLabel),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: years.map((year) {
              final selected = _draft.years.contains(year);
              return GestureDetector(
                onTap: () => setState(() {
                  final list = List<int>.from(_draft.years);
                  selected ? list.remove(year) : list.add(year);
                  _draft = _draft.copyWith(years: list);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFFEF2EC) : const Color(0xFFF5F2EE),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected ? const Color(0xFFE8714A) : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text('$year 年', style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500,
                    color: selected ? const Color(0xFFE8714A) : const Color(0xFF2D2419),
                  )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  Widget _buildFooter() { /* 同 Task 16：16f Footer，動態計數改為 _draft.activeCount */ }
}
```

### 17d. PenaltyListPage 接入篩選

```dart
// 狀態管理
PenaltyFilter _filter = const PenaltyFilter();

Future<void> _openFilter() async {
  final result = await PenaltyFilterBottomSheet.show(context, _filter);
  if (result != null) {
    setState(() => _filter = result);
    // 觸發裁罰列表重新拉取（傳入 city / districts / years 篩選參數）
    ref.read(penaltyFilterProvider.notifier).update((_) => result);
  }
}

void _removeFilter(String key) {
  if (key == 'region') {
    setState(() => _filter = _filter.copyWith(city: '', districts: []));
  } else if (key.startsWith('year_')) {
    final year = int.parse(key.substring(5));
    setState(() => _filter = _filter.copyWith(
      years: _filter.years.where((y) => y != year).toList(),
    ));
  }
  ref.read(penaltyFilterProvider.notifier).update((_) => _filter);
}
```

### 驗收清單

- [x] Header 篩選按鈕文字改為「篩選」（移除「地區」）
- [x] 無篩選條件：`AppTheme.inputBg` 底；有條件：`AppTheme.primaryBg` 底 + `AppTheme.primary` 邊框+字 + 圓形計數 Badge
- [x] 已套用 Chip 列（`_ActiveFilterChipsRow`）：動態顯示，地區紅色系（penaltyLightBg/penaltyRed）/ 年份藍色系（nonprofitBg/nonprofitText）每個 × 可單獨移除
- [x] `PenaltyFilterBottomSheet` 圓角 20px + Handle + Header + Footer 與 Task 16 視覺一致
- [x] 縣市 4 欄 GridView + `AnimatedSize` 行政區連動（多選 districts），選中橘色樣式
- [x] 年份近 3 年多選 Chip（`DateTime.now().year` 動態），選中橘色樣式
- [x] 清除全部重置 `PenaltyFilter`；套用後更新列表並顯示已套用 Chip
- [x] `penaltyFilterProvider`（StateProvider）+ `PenaltyFilter` 資料類別新建
- [x] `kCityDistricts` 移至 `lib/core/constants/city_districts.dart` 共用
- [x] `AppTheme` 新增 `nonprofitBorder`（`#C0D0F0`）token
- [x] `flutter analyze` 0 warnings/errors（2026-06-10）
- [x] PostgREST API 篩選實作：縣市/行政區用 `preschools!inner` 嵌入篩選；單年份用 `gte/lte`；多年份用 `or(and(...),and(...))` 精確比對（2026-06-11）

---

## Task 18：園所詳情頁收費資訊 Section ✅ 完成（2026-06-26）

**狀態：** ✅ 完成
**原型：** `docs/assets/screens/04-detail.html`（`fee-collapse` / `fee-year-tab` / `fee-row` 區塊）
**影響路徑：**
- `lib/domain/entities/fee.dart`（新建）
- `lib/data/models/fee_model.dart`（新建）
- `lib/domain/repositories/fee_repository.dart`（新建）
- `lib/data/datasources/remote/fee_remote_datasource.dart`（新建）
- `lib/data/repositories/fee_repository_impl.dart`（新建）
- `lib/core/constants/api_constants.dart`（新增 `feesTable`）
- `lib/providers/fee_providers.dart`（新建）
- `lib/presentation/detail/detail_page.dart`（新增 `_FeesCard` 等 Widget）

### 資料層架構

**Entity**（`domain/entities/fee.dart`）：純 Dart class，欄位對應 DB `fees` 表。

| Entity 欄位 | DB 欄位 | 型別 |
|-------------|---------|------|
| `schoolYear` | `school_year` | String |
| `ageGroup` | `age_group` | String（如 `"5歲"`） |
| `feeItem` | `fee_item` | String（如 `"學費"`） |
| `halfDay1st` | `half_day_1st` | int? |
| `fullDay1st` | `full_day_1st` | int? |
| `halfDay2nd` | `half_day_2nd` | int? |
| `fullDay2nd` | `full_day_2nd` | int? |

**API 端點：**
```
GET /rest/v1/fees?preschool_id=eq.{uuid}&order=school_year.desc,age_group.asc,fee_item.asc
```

**注意事項：**
- `fees` 表需對 `anon` 和 `authenticated` 授予 SELECT 權限（預設只有 `service_role`）
- SQL：`GRANT SELECT ON public.fees TO anon, authenticated;`（2026-06-26 已執行）

### UI 設計（`_FeesCard`）

```
Container (白底圓角 16px 卡片，同 _SectionCard 規格)
├── Row header
│   ├── 32×32 圓角 8px 圖示背景（AppTheme.publicSchoolBg #EBF8EF）
│   │   └── document.svg 16px（AppTheme.publicSchoolText #2E9A5A）
│   ├── 「收費資訊」16px w600
│   └── AnimatedRotation 箭頭（展開/收合切換，250ms）
└── AnimatedSize（300ms，easeOut）
    └── _expanded ? 內容 : SizedBox(width: ∞, height: 0)
        ├── _YearTabs（學年度多 Tab 時顯示）
        │   ├── active：AppTheme.primaryBg 底 + AppTheme.primary 字
        │   └── inactive：AppTheme.inputBg 底 + AppTheme.textSecondary 字
        ├── _FeeColumnHeader（「半日班」「全日班」右對齊）
        └── 各 ageGroup 分區
            ├── _AgeGroupHeader（分區小標題，多組時顯示）
            └── _FeeRow × N（費用項目行）
                ├── feeItem 名稱（Expanded）
                ├── halfDay1st（64px 右對齊）
                └── fullDay1st（64px 右對齊）
```

**顯示邏輯：**
- 預設**收起**（`_expanded = false`），裁罰紀錄優先可見
- 金額格式：`1,500 元` / `—`（null）
- loading → 卡片殼 + 20px spinner；error → 卡片殼 + 錯誤文字
- 空資料 → 「尚無收費資料」
- 學年度 Tab 切換，年份排序：最新在前

### 驗收清單

- [x] `Fee` Entity 純 Dart class，無 Flutter / fromJson 依賴
- [x] `FeeModel.fromJson` 正確映射所有欄位（含 null 安全）
- [x] `feesByPreschoolProvider`（`FutureProvider.autoDispose.family<List<Fee>, String>`）
- [x] 詳情頁 ListView 插入 `_FeesCard`（位於基本資訊後、裁罰紀錄前）
- [x] Section 標題：`AppTheme.publicSchoolBg` 圖示背景 + `document.svg`
- [x] 預設**收起**（`_expanded = false`），點箭頭展開
- [x] `AnimatedSize` 展開/收合動畫（300ms easeOut）
- [x] 展開後顯示學年度 Tab（多學年時）+ 欄位表頭 + 費用列表
- [x] 多年齡組時顯示分區小標題（`_AgeGroupHeader`）
- [x] 金額 null → `—`，有值 → 千分位格式（`1,500 元`）
- [x] loading 狀態顯示小 spinner（卡片殼常駐）
- [x] error 狀態顯示錯誤文字（卡片殼常駐，不再 `SizedBox.shrink`）
- [x] `GRANT SELECT ON public.fees TO anon, authenticated` 已執行（修正 401）
- [x] `flutter analyze` 0 warnings/errors（2026-06-26）

---

## Task 19：詳情頁資料一致性 + 移除失效外連 ✅ 完成（2026-06-29）

### 背景

實機測試發現兩個問題：
1. **列表頁與詳情頁資料不一致**：同一園所，列表顯示清洗後的正確資料（名稱、地址、核定人數），詳情頁卻顯示資料清洗前的舊版本（亂碼名、含 `[508]` 郵遞區號的原始地址、核定人數空白）。
2. **「查看原始裁罰公文」外連跳錯誤**：點擊後 in-app webview 顯示「請至全國教保資訊網查詢」訊息，看不到裁罰公文。

### 19a. 詳情頁快取邏輯修正（資料一致性）

**根因**：`PreschoolRepositoryImpl.getById()` 採「快取優先」，有快取就直接回傳、永不刷新；且 `PreschoolLocalDataSource.get()` 僅在「有時間戳」時才檢查過期，舊版 App 寫入的無時間戳快取永不過期，髒資料長期殘留。

**修正**：
- `getById()` 改為**網路優先**：有網路一律抓最新並更新快取，僅網路錯誤才落回快取（離線瀏覽）
- `get()` 改為**無時間戳一律視為過期**（`int.tryParse(tsStr ?? '') ?? 0`），自動清掉舊版殘留髒資料

### 19b. 移除「查看原始裁罰公文」按鈕

**根因**：全國教保網對 `punish_view.aspx?sch=...` 深層連結有防護機制，頁面含 `<script>alert('...請至全國教保資訊網查詢...');window.close();</script>`。桌面瀏覽器會擋 `window.close()`（按掉 alert 後表格仍在），但手機 in-app webview 與外部 Safari 都會執行 `window.close()`，導致無法顯示。**手機端無解。**

**決策**：直接移除按鈕。裁罰完整內容（日期、文號、處分依據、違反規定、負責人、罰鍰）App 內已全部顯示，符合「官網下架、App 永久備份」的核心價值。DB 的 `source_url` 欄位保留（不影響），僅 App 端不再顯示外連。

### 驗收清單

- [x] `getById()` 改網路優先、快取作離線後備（`preschool_repository_impl.dart`）
- [x] `get()` 無時間戳視為過期，清除舊版髒快取（`preschool_local_datasource.dart`）
- [x] 列表頁與詳情頁資料一致（實機驗證：小奈米幼兒園正常顯示）
- [x] 移除裁罰卡片「查看原始裁罰公文」按鈕（`detail_page.dart`）
- [x] `launchUrl` import 保留（電話撥號仍使用）
- [x] `flutter analyze` 0 warnings/errors（2026-06-29）

---

## Task 20：托嬰中心整合 — 全域模式切換（Phase 1）✅ 完成（2026-07-03）

### 背景

依「托嬰中心地圖整合與獨立資料庫架構設計規劃.md」§3，採**全域 Segmented Control** 切換幼兒園/托嬰中心模式（三個 bottom tab 不變）。DB（1,925 筆托嬰中心）與座標已於 2026-07-03 就緒。資料層與幼兒園完全獨立，未來可一鍵抽離成獨立 App。

### 新增檔案

| 檔案 | 內容 |
|------|------|
| `lib/domain/entities/childcare.dart` | 純 Dart Entity（空位/評鑑/準公共等欄位） |
| `lib/domain/repositories/childcare_repository.dart` | `IChildcareRepository` 介面 |
| `lib/data/models/childcare_model.dart` | fromJson（座標共用 `PreschoolModel.parseLocation`） |
| `lib/data/datasources/remote/childcare_remote_datasource.dart` | PostgREST `childcare_centers`（search/getById/getAllForMap） |
| `lib/data/repositories/childcare_repository_impl.dart` | Repository 實作 |
| `lib/providers/app_mode_provider.dart` | `AppMode` enum + `appModeProvider`（StateProvider） |
| `lib/providers/childcare_providers.dart` | 搜尋 filter/notifier + 詳情 + 地圖 providers |
| `lib/presentation/detail/childcare_detail_page.dart` | 托嬰詳情頁（收托進度看板 + §107 警語） |
| `lib/presentation/widgets/childcare_card.dart` | 搜尋結果卡片（空位綠字 + 評鑑藍字） |
| `tool/childcare_smoke_test.dart` | 資料層煙霧測試（純 Dart，直連 Supabase 驗證） |

### 修改檔案

- `preschool_model.dart`：抽出公用 `parseLocation()`（`_ewkbDouble` 保留原處不動）
- `api_constants.dart`：`childcareTable` / `nearbyChildcareRpc`
- `app_shell.dart`：body 頂部全域 Segmented Control［幼兒園｜托嬰中心］+ `MediaQuery.removePadding` 防內頁重複留白
- `map_page.dart`：`_MapItem` 統一 view-model；托嬰 Marker 依空缺著色（有空缺綠 `#3BAF6A`／額滿灰）、裁罰紅 badge；chips/圖例/摘要卡依模式切換；摘要卡顯示空位+評鑑+準公共
- `search_page.dart`：雙模式（分開累積分頁）；托嬰 chips：只看有空缺／公設民營／社區公托／私立／準公共／評鑑優等/甲等
- `home_page.dart`：標題/副標/搜尋提示依模式切換；托嬰模式裁罰 feed 顯示 §107 建置中卡片
- `penalty_list_page.dart`：托嬰模式顯示 §107 空狀態頁
- `type_tag.dart`：支援托嬰類型配色（公設民營綠/社區公托藍/私立紫），「社區公共托育家園」縮寫顯示「社區公托」
- `app_router.dart`：新增 `/childcare/:id` 路由

### Supabase 補充設定

- `grant_childcare_tables_to_anon` migration：`GRANT SELECT TO anon, authenticated` + `GRANT EXECUTE ON nearby_childcares`（煙霧測試抓到 401，與 fees 2026-06-26 同類問題）

### 驗收清單

- [x] `Childcare` Entity 純 Dart，無 Flutter/fromJson 依賴
- [x] `ChildcareModel.fromJson` 欄位映射（`area`→`district`、EWKB location）
- [x] `appModeProvider` 全域切換，首頁/地圖/搜尋/裁罰全部跟隨
- [x] AppShell Segmented Control（切換動畫 180ms）
- [x] 地圖托嬰 Marker：有空缺綠/額滿灰/裁罰紅 badge；圖例同步切換
- [x] 地圖篩選 chips（托嬰）：有空缺/公設民營/社區公托/私立/準公共/有裁罰
- [x] 地圖摘要卡（托嬰）：剩餘空位+評鑑+準公共 badge，CTA → `/childcare/:id`
- [x] 搜尋頁雙模式：條件/卡片/空狀態/分頁累積各自獨立，模式切換清空
- [x] 托嬰詳情頁：收托進度條 + 大字空位 + 「收托人數自行回報」警語 + §107 裁罰警語 + 電話撥號
- [x] 模式切換時地圖選取/篩選、搜尋累積結果正確重置
- [x] 資料層煙霧測試通過（anon key 直連，EWKB 座標/欄位/篩選正確）
- [x] `flutter build web` 編譯成功
- [x] `flutter analyze` 0 issues（2026-07-03）

### 待補（Phase 2）

- [x] 托嬰中心進階篩選面板 `ChildcareFilterBottomSheet`（縣市 Grid + 行政區連動 + 機構類型 + 評鑑複選（優等/甲等/乙等，與 DB 值核對）+ 有空缺/準公共 Toggle；chips 列加縣市顯示；2026-07-03 完成，analyze 0 issues + web build 通過）
- [ ] 托嬰詳情頁：同地址/同負責人換牌警示（規劃 §3.3）
- [x] 托嬰裁罰資料接入（2026-07-03 完成）：
  - 新增 `ChildcarePenalty` entity（`childcareId` 可 null、`isMatched`/`isUnregistered`）+ model（嵌入 `childcare_centers` join）+ datasource 兩方法 + repository + providers（feed 分頁/首頁最新/詳情頁 by center）
  - 新增 `ChildcarePenaltyCard`：比對到 → 可點進 `/childcare/:id`；未比對 → 不可點 + 「⚠️ 未在立案名冊中」；未立案 → 紅色高亮「非法營運」標籤
  - 裁罰專區托嬰模式：真資料 feed（無限捲動累積 + 下拉刷新）+ §107 警語常駐橫幅
  - 首頁托嬰模式：最新 5 筆裁罰 feed（空資料時 fallback §107 說明卡）
  - 托嬰詳情頁：`has_penalty` 時載入該中心裁罰明細（日期/違法條文/事實摘要/負責人）
  - 資料層煙霧測試 `tool/childcare_penalty_smoke_test.dart` 通過（anon key + 嵌入 join）；analyze 0 issues + web build 通過
- [ ] 首頁「找幼兒園/找托嬰中心」雙入口按鈕（規劃 §2.1，現以全域切換取代）
