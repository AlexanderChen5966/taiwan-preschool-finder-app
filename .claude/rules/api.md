# Supabase PostgREST API 規則

## 欄位名稱對照（DB ↔ Flutter）

| DB 欄位 | Flutter entity 欄位 | 說明 |
|---------|-------------------|------|
| `area` | `district` | 鄉鎮市區。API params 傳 `area`，entity 存 `district` |
| `has_penalty` | `hasPenalty` | boolean |
| `penalty_count` | `penaltyCount` | int |
| `location` | `latitude` / `longitude` | geography(Point,4326)，以 EWKB hex 回傳 |

## PostgREST 篩選語法

| 需求 | 正確寫法 | 錯誤寫法 |
|------|---------|---------|
| 單值相等 | `params['type'] = 'eq.公立'` | — |
| 多值 IN | `params['type'] = 'in.(公立,私立)'` | ~~多個 `eq.` 參數~~ |
| 模糊搜尋 | `params['name'] = 'ilike.*關鍵字*'` | — |
| NOT NULL | `params['location'] = 'not.is.null'` | — |
| 鄉鎮市區 | `params['area'] = 'eq.板橋區'` | ~~`params['district']`~~ |

## getAllForMap() 必要 select 欄位

`id,name,city,area,address,type,has_penalty,penalty_count,location`

省略 `type`、`area`、`address` 將導致地圖摘要卡片顯示不完整。

## geography 欄位解析

Supabase `geography(Point, 4326)` 以 EWKB hex 字串回傳，不是 GeoJSON。
解析邏輯在 `lib/data/models/preschool_model.dart`（`_ewkbDouble` 方法）。
EWKB 格式：`01`（byte order）+ `01000020`（Point+SRID flag）+ `E6100000`（SRID 4326）+ 16 hex（X/longitude）+ 16 hex（Y/latitude）。

## 端點列表

| 功能 | 端點 |
|------|------|
| 搜尋園所 | `GET /rest/v1/preschools` |
| 地圖全部園所 | `GET /rest/v1/preschools`（limit 2000, location not null） |
| 園所詳情 | `GET /rest/v1/preschools?id=eq.{uuid}&select=*,penalties(*),fees(*)` |
| 最新裁罰 | `GET /rest/v1/penalties?order=penalty_date.desc` |
| 縣市列表 | `GET /rest/v1/rpc/get_distinct_cities` |
