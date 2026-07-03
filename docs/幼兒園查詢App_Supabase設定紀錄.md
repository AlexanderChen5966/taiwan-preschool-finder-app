# 幼兒園查詢 App — Supabase 設定紀錄

> 版本：v1.4｜日期：2026-07-03｜狀態：進行中

---

## 專案資訊

| 項目 | 值 |
|------|-----|
| **Project Name** | `preschool-finder-tw` |
| **Region** | Northeast Asia (Tokyo) |
| **Plan** | Free |

---

## 建立新專案步驟

### Step 1：登入

前往 [supabase.com](https://supabase.com) → **Start your project** → GitHub 登入

### Step 2：建立 Organization（第一次才需要）

- Name：填自己或團隊名稱
- Plan：Free

### Step 3：建立新專案

| 欄位 | 值 |
|------|-----|
| Name | `preschool-finder-tw` |
| Database Password | 自訂強密碼（存入密碼管理器，之後無法再查看） |
| Region | Northeast Asia (Tokyo) |
| Pricing Plan | Free |

### Step 4：Security 設定（建立時勾選）

| 選項 | 設定 | 說明 |
|------|------|------|
| Enable Data API | ✅ 開啟 | Flutter App 透過 PostgREST 呼叫 API，必須開 |
| Automatically expose new tables | ❌ 關閉 | 手動控制哪些表對外可見，避免意外裸露 |
| Enable automatic RLS | ✅ 開啟 | 新建資料表自動啟用 RLS，防止忘記手動設定 |

---

## API 金鑰

到 **Project Settings → API** 取得以下金鑰，存入 `.env`：

| 環境變數 | 說明 | 用途 |
|---------|------|------|
| `SUPABASE_URL` | Project URL | Flutter App + 爬蟲 |
| `SUPABASE_ANON_KEY` | anon public | Flutter App（RLS 限讀） |
| `SUPABASE_SERVICE_KEY` | service_role secret | 爬蟲寫入（**勿外洩、加入 .gitignore**） |

---

## 擴充套件（Extensions）

到 **Database → Extensions** 啟用：

| 擴充套件 | 用途 |
|---------|------|
| `postgis` | 地理座標查詢（附近園所功能） |
| `pg_trgm` | 中文模糊搜尋（園所名稱搜尋） |

---

## 資料表建立 SQL

到 **SQL Editor → New query** 執行：

```sql
-- 園所基本資料
CREATE TABLE preschools (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code          varchar UNIQUE NOT NULL,
  name          varchar NOT NULL,
  city          varchar,
  area          varchar,
  type          varchar,
  address       text,
  phone         varchar,
  principal     varchar,
  capacity      int,
  quasi_public_years varchar,
  status        varchar DEFAULT 'active',
  location      geography(Point, 4326),
  permit_number varchar,
  permit_date   varchar,
  license_number varchar,
  website       text,
  has_penalty   boolean DEFAULT false,
  penalty_count int DEFAULT 0,
  created_at    timestamptz DEFAULT now(),
  updated_at    timestamptz DEFAULT now()
);

-- 裁罰紀錄
CREATE TABLE penalties (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  preschool_id   uuid REFERENCES preschools(id) ON DELETE CASCADE,
  penalty_date   date,
  violation_law  text,
  penalty_amount int,
  penalty_type   varchar,
  description    text,
  source_url     text,
  created_at     timestamptz DEFAULT now()
);

-- 收費資訊（B方案：per-item × age_group × semester）
CREATE TABLE fees (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  preschool_id uuid REFERENCES preschools(id) ON DELETE CASCADE,
  school_year  varchar,
  age_group    varchar,
  fee_item     varchar,
  period       varchar,
  half_day_1st int,
  full_day_1st int,
  half_day_2nd int,
  full_day_2nd int,
  created_at   timestamptz DEFAULT now(),
  UNIQUE (preschool_id, school_year, age_group, fee_item)
);

-- 評鑑紀錄（2026-06-10 新增）
CREATE TABLE evaluations (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  preschool_id  uuid REFERENCES preschools(id) ON DELETE CASCADE,
  school_year   varchar NOT NULL,
  eval_date     varchar,
  result        varchar,
  created_at    timestamptz DEFAULT now(),
  UNIQUE (preschool_id, school_year)
);
```

---

## 索引建立 SQL

```sql
CREATE INDEX ON preschools(city, area);
CREATE INDEX ON preschools(type);
CREATE INDEX ON preschools USING GIN (name gin_trgm_ops);
CREATE INDEX ON preschools USING GIST (location);
CREATE INDEX ON preschools(has_penalty);
CREATE INDEX ON penalties(preschool_id);
CREATE INDEX ON penalties(penalty_date DESC);
CREATE INDEX ON fees(preschool_id, school_year);
CREATE INDEX ON fees(age_group);
CREATE INDEX ON evaluations(preschool_id);
```

---

## RLS 策略 SQL

```sql
-- 啟用 RLS（若 Step 4 已開啟 automatic RLS，建立資料表時會自動執行）
ALTER TABLE preschools   ENABLE ROW LEVEL SECURITY;
ALTER TABLE penalties    ENABLE ROW LEVEL SECURITY;
ALTER TABLE fees         ENABLE ROW LEVEL SECURITY;
ALTER TABLE evaluations  ENABLE ROW LEVEL SECURITY;

-- anon 可讀取（公開資料）
CREATE POLICY "Public read preschools"   ON preschools   FOR SELECT USING (true);
CREATE POLICY "Public read penalties"    ON penalties    FOR SELECT USING (true);
CREATE POLICY "Public read fees"         ON fees         FOR SELECT USING (true);
CREATE POLICY "Public read evaluations"  ON evaluations  FOR SELECT USING (true);

-- service_role 寫入權限
GRANT SELECT, INSERT, UPDATE, DELETE ON evaluations TO service_role;
-- 2026-06-29 補：preschools / penalties 原僅授到 UPDATE，去重需 DELETE（見 migrations/0001）
GRANT DELETE ON preschools TO service_role;
GRANT DELETE ON penalties  TO service_role;
```

---

## 附近園所 RPC 函式

```sql
CREATE OR REPLACE FUNCTION nearby_preschools(
  lat       double precision,
  lng       double precision,
  radius_km double precision DEFAULT 2
)
RETURNS SETOF preschools AS $$
  SELECT *
  FROM preschools
  WHERE ST_DWithin(
    location,
    ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography,
    radius_km * 1000
  )
  ORDER BY location <-> ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography
  LIMIT 50;
$$ LANGUAGE sql STABLE;
```

---

## 幼兒園優化擴充（規劃中，待執行）

> 2026-06-29 規劃。對應 MVP需求文件 §6.4。安全燈號與裁罰分類標籤需爬蟲同步支援；負責人跨園警示僅需 RPC 函式。

### 新增欄位 DDL

```sql
-- 安全燈號（由爬蟲依 violation_category 計算後寫入）
ALTER TABLE preschools
  ADD COLUMN IF NOT EXISTS safety_level varchar DEFAULT 'green'
    CHECK (safety_level IN ('green', 'yellow', 'red'));

-- 裁罰違規分類（由爬蟲依關鍵字對照表自動分類）
ALTER TABLE penalties
  ADD COLUMN IF NOT EXISTS violation_category varchar;
```

### 新增索引

```sql
CREATE INDEX IF NOT EXISTS idx_preschools_safety_level  ON preschools(safety_level);
CREATE INDEX IF NOT EXISTS idx_penalties_violation_category ON penalties(violation_category);

-- 同地址 / 同負責人查詢（詳情頁每次載入觸發，建議建索引）
CREATE INDEX IF NOT EXISTS idx_preschools_address   ON preschools(address);
CREATE INDEX IF NOT EXISTS idx_preschools_principal ON preschools(principal);
```

### 負責人跨園警示 RPC

```sql
CREATE OR REPLACE FUNCTION get_principal_penalty_summary(
  principal_name varchar,
  exclude_id uuid DEFAULT NULL
)
RETURNS json AS $$
  SELECT json_build_object(
    'count', COUNT(*),
    'school_names', json_agg(name ORDER BY name)
  )
  FROM preschools
  WHERE principal = principal_name
    AND has_penalty = true
    AND (exclude_id IS NULL OR id <> exclude_id)
    AND status = 'active';
$$ LANGUAGE sql STABLE;

GRANT EXECUTE ON FUNCTION get_principal_penalty_summary TO anon, authenticated;
```

### 違規分類對照表（爬蟲邏輯參考）

| 分類（`violation_category` 值） | 比對關鍵字（對 `description` + `violation_law` 全文比對，順序即優先序） |
|-------------------------------|----------------------------------------------------------------------|
| `不當對待幼兒` | 不當對待、體罰、凌虐、虐、性騷、性侵、不當管教、身心暴力 |
| `未具資格教保人員` | 未具教保服務人員資格、未具資格、不具教保、未取得教保服務人員資格、無教保服務人員資格 |
| `超收幼兒` | 超收、逾核定、超過核定招收、超額招收 |
| `師生比未符規定` | 師生比、照顧比、未依規定配置教保服務人員、編制 |
| `幼童專用車違規` | 幼童專用車、專用車、校車、超載、交通車 |
| `行政與收費違規` | 收費、退費、收退費、財務、未公開、帳冊、收取費用 |
| `其他違規` | （不符合以上任何關鍵字） |

`safety_level` 更新邏輯：取該園所所有裁罰中最嚴重的 `violation_category` 決定：
- `不當對待幼兒` 或 `未具資格教保人員` → `red`
- 其他分類 → `yellow`
- 無裁罰（`has_penalty = false`） → `green`

---

## 托嬰中心整合（✅ 2026-07-02 已於 Supabase 建立）

> 2026-06-11 規劃、2026-07-02 執行。詳見「托嬰中心地圖整合與獨立資料庫架構設計規劃.md」。資料完全獨立於 preschools，未來可一鍵抽離成獨立 App。
>
> **執行方式**：透過 Supabase MCP `apply_migration`（migration 名稱：`create_childcare_centers_and_penalties`）一次建立兩張表 + 索引 + RPC + RLS。已驗證兩表 RLS 皆啟用、各含 1 條 Public read 政策、`nearby_childcares` 3 參數函式建立成功。

### 資料表 DDL（✅ 已執行）

```sql
-- 托嬰中心基本資料
CREATE TABLE childcare_centers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code varchar UNIQUE NOT NULL,                  -- 機構代碼（crc CW 代號，用於 upsert）
  name varchar NOT NULL,
  city varchar NOT NULL,
  area varchar NOT NULL,
  type varchar NOT NULL,                         -- 公設民營/社區公共托育家園/私立/準公共
  address text NOT NULL,
  phone varchar,
  principal varchar,
  total_capacity int DEFAULT 0,                  -- 核定收托人數
  current_capacity int DEFAULT 0,                -- 實際收托人數
  vacancy int GENERATED ALWAYS AS (total_capacity - current_capacity) STORED, -- 空位（自動計算）
  evaluation_result varchar,                     -- 評鑑結果（優等/甲等/乙等...）
  is_quasi_public boolean DEFAULT false,
  website text,
  location geography(Point, 4326),
  status varchar DEFAULT 'active',
  has_penalty boolean DEFAULT false,
  penalty_count int DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- 托嬰中心裁罰紀錄（childcare_id 可 NULL：未比對到的裁罰仍保留）
CREATE TABLE childcare_penalties (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  childcare_id uuid REFERENCES childcare_centers(id) ON DELETE SET NULL,
  institution_name varchar NOT NULL,             -- 裁罰來源原始機構名（一定填）
  penalty_date date NOT NULL,
  violation_law text NOT NULL,
  penalty_amount int,
  penalty_type varchar,
  description text,
  responsible_person varchar,                    -- 行為人/負責人（裁罰常以此名義登記）
  is_unregistered boolean DEFAULT false,         -- 未立案機構（必然未比對到）
  source_url text,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX idx_childcare_city_area ON childcare_centers(city, area);
CREATE INDEX idx_childcare_type ON childcare_centers(type);
CREATE INDEX idx_childcare_location ON childcare_centers USING GIST(location);
CREATE INDEX idx_childcare_is_quasi_public ON childcare_centers(is_quasi_public);
CREATE INDEX idx_childcare_penalties_center_id ON childcare_penalties(childcare_id);
CREATE INDEX idx_childcare_penalties_date ON childcare_penalties(penalty_date DESC);
```

### RLS + 權限（✅ 已執行）

> RLS 讀取政策於 `create_childcare_centers_and_penalties` migration 建立；service_role 的 GRANT 於 `grant_childcare_tables_to_service_role` migration 補上（2026-07-02），供爬蟲寫入。

```sql
ALTER TABLE childcare_centers   ENABLE ROW LEVEL SECURITY;
ALTER TABLE childcare_penalties ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public read childcare_centers"   ON childcare_centers   FOR SELECT USING (true);
CREATE POLICY "Public read childcare_penalties" ON childcare_penalties FOR SELECT USING (true);

GRANT SELECT, INSERT, UPDATE, DELETE ON childcare_centers   TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON childcare_penalties TO service_role;
```

### 附近托嬰中心 RPC（✅ 已執行）

```sql
CREATE OR REPLACE FUNCTION nearby_childcares(
  lat double precision,
  lng double precision,
  radius_km double precision DEFAULT 2
)
RETURNS SETOF childcare_centers AS $$
  SELECT *
  FROM childcare_centers
  WHERE ST_DWithin(
    location,
    ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography,
    radius_km * 1000
  )
  ORDER BY location <-> ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography
  LIMIT 50;
$$ LANGUAGE sql STABLE;
```

### 同地址 / 同負責人查詢模式（詳情頁）

```
# 同地址歷史園所（§6.4.4）
GET /rest/v1/preschools
  ?address=eq.{當前地址}
  &id=neq.{當前 uuid}
  &select=id,name,type,has_penalty,penalty_count,status,principal

# 同負責人所有園所（§6.4.3 B）
GET /rest/v1/preschools
  ?principal=eq.{負責人姓名}
  &id=neq.{當前 uuid}
  &select=id,name,type,has_penalty,penalty_count,status
```

> 兩個查詢在詳情頁載入時並行發出（`FutureProvider`），結果於 UI 組合判斷最高風險等級：
> - 同地址 + 同負責人 + 對方 `has_penalty = true` → 紅色強警示
> - 同地址 + 對方 `has_penalty = true` → 橘色警示
> - 其他 → 灰色資訊

---

### 裁罰資料來源與比對

- **唯一主來源**：`https://crc.sfaa.gov.tw/ChildYoungLaw/Sanction`（地方頁與 nodeid=1126 皆轉導至此）
- **比對策略**：對「裁罰對象 + 備註欄」做全文比對 `childcare_centers.name`（正規化臺/台、去縣市前綴、全形括號）；命中設 `childcare_id`，未命中保留 `institution_name` + 標記 `is_unregistered`
- **資料量**：依《兒少權法》§107 僅「停辦」等級公告，全台可能僅數十筆
- **更新頻率**：空位數每月一次、基本資料每季一次（見規劃文件 §3）

---

## 完成清單

- [x] 建立 Supabase 專案
- [x] 取得並儲存 API 金鑰
- [x] 啟用 postgis、pg_trgm 擴充
- [x] 建立三張資料表
- [x] 建立索引
- [x] 設定 RLS 策略
- [x] 建立 nearby_preschools RPC 函式
- [x] 匯入 data.gov.tw 園所名錄（8,433 筆）
- [x] Geocoding（Google Maps API 全量，成功 7,433 所，失敗 0）
- [x] 執行裁罰爬蟲首次（2026-05-28，596 筆園所，17 筆 no_match）
- [x] 修正爬蟲 bug（兩階段架構、無限翻頁防護）
- [x] 執行裁罰爬蟲第二次（2026-05-29，94 頁，931 筆園所，1,511 筆裁罰記錄，22 筆 no_match）
- [x] 建立 name_mapping.json（7 筆：委託單位更換、改名、前後身）
- [x] 手動補建名錄缺漏園所（4 筆，使用 ZNEW 暫代碼：Z03001/Z03002/Z31001/Z10001）
- [x] 新增 UNIQUE 約束：`penalties(preschool_id, penalty_date, penalty_type)`
- [x] 執行 preschool_scraper 補建缺漏園所（2026-06-02，691 頁，新增 204 筆，跳過 6,699 筆）
- [x] 執行 geocode-google 補建新增園所座標（2026-06-04 完成，208 筆補齊）
- [x] 重跑裁罰爬蟲補抓 name_mapping 7 筆（2026-06-04 完成，菲曼伲 1 筆 + 中芸 5 筆寫入）
- [x] 修正裁罰爬蟲已知問題（2026-06-04）：B2 縣市篩選、C2 retry、D1 responsible_person 欄位、D2 source_url、E 臺/台正規化
- [x] DB 新增 `penalties.responsible_person varchar` 欄位（2026-06-04）
- [x] 建立 GitHub Actions 每月排程（`.github/workflows/crawl-penalties.yml`，2026-06-04）
- [x] DB city 欄位資料清洗：`UPDATE preschools SET city = REGEXP_REPLACE(city, '^\[\d+\]', '') WHERE city ~ '^\[\d+\]'`，全 8,641 筆正規化為乾淨縣市名（2026-06-05）
- [x] 建立 `get_distinct_cities()` RPC 函式（`SELECT DISTINCT city`，`GRANT EXECUTE TO anon`）（2026-06-05）
- [x] DB 新增 `quasi_public_years varchar` 欄位（2026-06-08，儲存準公共合約學年）
- [x] DB 新增 `status varchar DEFAULT 'active'` 欄位（2026-06-09，園所狀態：active/closed/unknown）
- [x] 執行 fix-types 修正非營利/準公共類型（2026-06-09，非營利 550 筆、準公共 2,090 筆）
- [x] 修正亂碼園所名稱 5 筆 + 刪除重複 ZNEW0071（2026-06-09）
- [x] 補建缺漏園所 15 筆 + 職場互助中心 type 修正 10 筆（2026-06-09）
- [x] 建立 fees 資料表（B方案：per-item × age_group × semester，UNIQUE 約束）（2026-06-09）
- [x] fees 權限設定：`GRANT SELECT, INSERT, UPDATE, DELETE ON public.fees TO service_role`（2026-06-09）
- [x] fees 補授 anon / authenticated 讀取權限：`GRANT SELECT ON public.fees TO anon, authenticated`（2026-06-26，修正 Flutter App 401 錯誤）
- [x] 收費爬蟲測試成功（1 間園所，28 筆寫入，school_year=114）（2026-06-09）
- [x] 收費爬蟲 CAPTCHA 效能優化：`_wait_modal_ready()` 200ms 間隔 / 8s 上限（方案 B）（2026-06-10）
- [x] DB 新增 preschools 欄位：`permit_number varchar`、`permit_date varchar`、`website text`、`license_number varchar`（2026-06-10）
- [x] 建立 evaluations 資料表（preschool_id + school_year UNIQUE）+ RLS + GRANT（2026-06-10）
- [x] preschool_scraper 新增欄位擷取：設立許可文號（lblRegNum）、核准設立日期（lblRegDate）、設立許可證號（lblRegId）、園所網址（hlUrl）、評鑑紀錄（GridView11）（2026-06-10）
- [x] 收費爬蟲全量執行（22 縣市分批，跳過非營利）——2026-06-26 全台完成（6,318 間成功、178,532 筆、CAPTCHA 失敗 0、無收費明細 100、跳過非營利 457）
  - 覆蓋率：準公共 99.6%、公立 84.6%、私立 54.9%、非營利 0%（設計排除）
  - 缺口原因：私立申報為自願制，約 45% 未向教育部申報收費，非爬蟲遺漏（DB 找不到：0 筆）
  - 詳細執行紀錄見 `preschool-finder-crawler/fee_crawl_progress.md`
- [x] preschools-full 全量更新完成（691 頁，permit/website/principal/capacity 覆蓋率約 80%，evaluations 15,292 筆）（2026-06-11）
- [x] 修正收費爬蟲「無收費連結」誤判：職場互助教保中心無收費連結改歸類 no_data（2026-06-11）
- [x] 托嬰中心整合：建立 childcare_centers / childcare_penalties 表 + 6 索引 + RLS（Public read）+ service_role GRANT + nearby_childcares RPC（2026-07-02，透過 MCP migration `create_childcare_centers_and_penalties` + `grant_childcare_tables_to_service_role`）
- [x] 托嬰中心全台爬取完成：`childcares` 寫入 **1,925 筆**，21/22 縣市與網站筆數一致（桃園差 15 筆為網站自身計數異常，第 16 頁空頁已實證）；新北 379/臺北 302 筆以 townId 分區突破 300 筆查詢上限（2026-07-03）
- [x] 托嬰中心 geocoding 完成：1,925/1,925 全數定位（Google Maps，失敗 0）；修正 9 筆離群錯點（含波羅的海極端錯點、臺北/淡水同名路錯區），台灣範圍外 0 筆（2026-07-03）
- [x] 托嬰中心 type 修正：「公私協力」「公辦民營」歸公設民營（DB 修正 9 筆 + 爬蟲關鍵字更新）。最終分布：私立 1,418、公設民營 381、社區公共托育家園 126（2026-07-03）
- [x] nearby_childcares RPC 實測通過（臺北車站 2km 查詢正常）（2026-07-03）
- [x] 托嬰中心裁罰首爬完成：crc 兒少法裁罰專區 111 筆寫入 childcare_penalties（比對 13／未立案 14／未比對 84），13 間現役中心 has_penalty/penalty_count 已更新（2026-07-03）
- [x] 托嬰中心表補授 anon / authenticated 讀取權限：`GRANT SELECT ON childcare_centers, childcare_penalties TO anon, authenticated` + `GRANT EXECUTE ON nearby_childcares`（2026-07-03，migration `grant_childcare_tables_to_anon`；Flutter 煙霧測試抓到 401，與 fees 2026-06-26 同類問題）
- [x] 幼兒園優化 — 安全燈號：`preschools.safety_level varchar DEFAULT 'green' CHECK(green/yellow/red)` + `penalties.violation_category varchar` + 兩個索引（2026-06-29 執行完成）
- [x] 幼兒園優化 — 負責人跨園警示：`get_principal_penalty_summary(principal_name, exclude_id)` RPC + `GRANT EXECUTE TO anon, authenticated`（2026-06-29 執行完成）
- [x] 補回 service_role DELETE 權限：`GRANT DELETE ON preschools, penalties TO service_role`（2026-06-29，migrations/0001，原僅有 UPDATE）
- [x] 地址格式統一：去開頭 `[郵遞區號]`+縣市+鄉鎮、保留里鄰，全表約 1,764 筆完整地址正規化為街道層級（2026-06-29，migrations/0002；importer `normalize_address()` 防復發）
- [x] 大小寫 code 重複合併：`upsert on_conflict=code` 把 `011XSZ`/`011xsz` 視為不同 → 488 組重複合併、全表 code 統一大寫（2026-06-29，migrations/0003；importer `code.upper()` 防復發）
- [x] data.gov.tw 掉字（`?`）名稱：30 組重複合併 + 6 筆孤兒修正（2 筆待確認），`name_corrections.json`（37 筆）+ importer 依 code 修正防復發（2026-06-29）
- [x] 個案修正：永康芝蔴街（掉字+停業+補裁罰）、平安新村（補建 ZNEW0230 停辦+6 筆裁罰）、中芸非營利前後身去重、双葉/凱斯/唯崧前後身裁罰歸後身（2026-06-29，詳見 `no_match_analysis.md`）
- [x] 全表園所 8,665 → 8,145 筆（去除大小寫/掉字重複）（2026-06-29）
- [ ] 將 Supabase 金鑰加入 GitHub repo Secrets（手動操作，待補）

---

## Geocoding 策略

園所名錄（data.gov.tw CSV）不含經緯度，需另外 geocoding 才能支援地圖功能。

### 服務比較

| 服務 | 費用 | 精確度 | 限制 | 結論 |
|------|------|--------|------|------|
| **Nominatim（OpenStreetMap）** | 免費，無需申請 | 中 | 1 req/秒；**批量查詢違反使用條款，可能封 IP** | ⚠️ 有法律疑慮，不建議全量使用 |
| **TGOS（內政部）** | 免費 | 最高（台灣門牌 9 成） | 10,000 筆/日 | ❌ 不接受個人身份申請 |
| **Google Maps Geocoding API** | 每月 10,000 次免費，超過 $2–7/1000 次 | 高 | 3,000 req/分鐘 | ✅ 建議方案，6000 所在免費額度內 |
| **Map8 台灣圖霸** | 需洽詢 | 高（台灣本土） | 需洽詢 | 備用，台灣地址精確 |
| **HERE Maps** | 1,000 req/天免費 | 高 | 免費額度低 | 備用 |
| **Nominatim 自架** | 需自備伺服器 | 中 | 無限制 | 完全免費但維運成本高 |

### 執行方式

```bash
python main.py geocode
```

- 只處理 `location IS NULL` 的園所（可重複執行）
- 成功：直接寫入 PostGIS `POINT(lng lat)` 格式
- 失敗：記錄到 `geocode_failed.txt`

### 時間預估

全台約 6,000 所 × 1.1 秒（Nominatim 限速）≈ 約 1.8 小時

### 補齊失敗園所（Google Maps）

直接用 Google Maps Geocoding API 做全量 geocoding：

- 每月免費額度：**10,000 次**（2025/03/01 起，舊的 $200 月額度已取消）
- 全台幼兒園約 6,000 所，完全在免費額度內，**費用 $0**
- 超過 10,000 次後才計費（$2–7 / 1,000 次）
- 需綁定信用卡才能啟用，未超量不扣款
- 申請：[Google Cloud Console](https://console.cloud.google.com) → 啟用 Geocoding API → 取得 API Key

---

## 已知問題與解法

| 問題 | 原因 | 解法 |
|------|------|------|
| `Invalid API key` | 填入 Publishable key 而非 Service Key | 改用 Legacy tab 的 `service_role`（`eyJ` 開頭） |
| `SSL CERTIFICATE_VERIFY_FAILED` | 教育部伺服器憑證缺少 Subject Key Identifier | `requests.get(..., verify=False)` |
| `permission denied for table preschools` | service_role 未取得資料表權限 | 在 SQL Editor 執行 `GRANT SELECT, INSERT, UPDATE ON public.preschools TO service_role;` |
| Google Maps `REQUEST_DENIED` | Geocoding API 未啟用或未綁定信用卡 | Cloud Console → 啟用 Geocoding API → 確認 Billing 有有效付款方式 |
| `greenlet` 編譯失敗（Python 3.13） | playwright 版本過舊，greenlet 不支援 Python 3.13 | 升級至 `playwright==1.60.0` |
| 裁罰「檢視」click 無反應 | `<a>` 的 `onclick` 用 `window.open()` 開新視窗 + `return false` 阻止 href 執行；`dispatch_event` 和直接呼叫 `__doPostBack` 都無法觸發 popup | 用 Playwright `expect_popup()` + `locator.click()` 攔截彈出視窗；或解析 `onclick` 取出 URL 直接 `page.goto()` |
| 裁罰詳情頁面結構 | 詳情不在 UpdatePanel 內，而是獨立頁面 `./dtl/punish_view.aspx?sch=加密ID` | 從 `GridView1_lbView_N` 的 onclick 屬性正則取出 URL，直接導航即可 |
| 收費明細觸發 CAPTCHA | 點擊收費明細連結後出現圖形驗證碼對話框（`setPopup()` 是 inline modal，非新視窗） | ✅ 用 `ddddocr` 自動辨識，填入 `#txtVerify`，點擊 `#btnNext`（「下一步」） |
| CAPTCHA 確認按鈕找不到 | `#btnOK` 是隱藏 submit，visible 的「確定」按鈕也不可見 | 實際提交按鈕是 `#btnNext`（「下一步」），用 `click(force=True)` |
| CAPTCHA 輸入欄位找不到 | dialog 內的 text input 不是常見 id | 正確 id 是 `#txtVerify` |

---

## 全國教保資訊網頁面結構筆記

### 裁罰查詢（punishSearch.aspx）

- 搜尋欄位：`#txtKeyNameS`（園所名稱）、`#ddlCityS`（縣市）、`#btnSearch`（搜尋）
- 結果：`GridView1` 卡片列表，每頁 10 筆，有「下一頁」分頁
- 每筆卡片含「顯示更多」展開按鈕（前端 JS 切換，不觸發 PostBack）
- **裁罰檢視連結**：`<a id="GridView1_lbView_N">`
  - `href="javascript:__doPostBack(...)"` ← 不要用這個，會被 `return false` 阻止
  - `onclick="window.open('./dtl/punish_view.aspx?sch=加密ID', ...); return false;"` ← **實際機制**
- 正則取出 URL：`re.search(r"window\.open\('([^']+)'", onclick).group(1)`

### 裁罰詳情（punish_view.aspx?sch=...）

- 獨立頁面，不需登入或 CAPTCHA
- 表格欄位：

| 欄位 | 對應 DB 欄位 | 範例 |
|------|-------------|------|
| 處分日期 | `penalty_date` | 2024/01/08 |
| 處分時園名 | （比對用） | 基隆市私立人愛幼兒園 |
| 裁處文號 | `penalty_type` | 基府教前罰貳字第1120263555號 |
| 處分依據 | `violation_law` | 教保服務人員條例第41條第3款 |
| 違反之規定 | `description` | 第32條第2項 幼兒園進用未具資格者 |
| 負責人/行為人 | `description`（合併） | 負責人：舒逸雲 |
| 處分內容 | `penalty_amount`（解析數字） | 罰鍰：60,000 元 |

### 園所基本資料列表（pubSearch.aspx list）

列表頁每頁 9 筆，每筆卡片已含完整資料，**不需造訪詳情頁**。

| span/a ID | 欄位 | 備註 |
|-----------|------|------|
| `GridView1_lblSchName_N` | 園所名稱 | `<span>` |
| `GridView1_lblCity_N` | 縣市 | `<span>` |
| `GridView1_lblArea_N` | 鄉鎮區 | `<span>` |
| `GridView1_lblPub_N` | 設立別（公立/私立/非營利） | `<span>` |
| `GridView1_hlAddr_N` | 地址 | `<a>` 連結文字，前綴 `[郵遞區號]` 需去除 |
| `GridView1_lblTel_N` | 電話 | `<span>` |
| `GridView1_lblCharge_N` | 負責人 | `<span>` |
| `GridView1_lblGenStd_N` | 核定人數 | `<span>`，值含逗號需解析整數 |
| `GridView1_lblNoPunish_N` | 裁罰情形 | `<span>`，值為「無」或裁罰筆數 |
| `GridView1_lblRegNum_N` | 設立許可文號 | `<span>` |
| `GridView1_lblRegDate_N` | 核准設立日期 | `<span>` |
| `GridView1_lblRegId_N` | 設立許可證號 | `<span>` |
| `GridView1_hlUrl_N` | 園所網址 | `<a>` href，可能有無效前綴需清理 |
| `GridView1_GridView11_{N}_lblSYear_{M}` | 評鑑學年度 | 巢狀 GridView，M=0 起算 |
| `GridView1_GridView11_{N}_lblDate_{M}` | 評鑑日期 | 巢狀 GridView |
| `GridView1_GridView11_{N}_lblResult_{M}` | 評鑑結果 | 巢狀 GridView |

- 每筆卡片有「顯示更多」按鈕（`GridView1_btnMore_N`），點後才顯示地址等詳細欄位
- 列表頁含評鑑子表格（`GridView1_GridView11_N`），每間園所可有多筆評鑑紀錄（一對多），寫入 evaluations 資料表

### 收費查詢（pubSearch.aspx 收費明細）

- 搜尋欄位同裁罰頁
- 收費明細連結：`<a id="GridView1_lbChgList_N" onclick="setPopup();">`
- `setPopup()` 是 **inline modal**（操作 `#ChgPanel` / `#divModal`），不是新視窗
- 觸發後出現 **CAPTCHA 圖形驗證碼**
- ✅ 用 `ddddocr`（開源 OCR）可自動辨識，首次測試即成功
- CAPTCHA 元素：圖片在 `#divModal img`，輸入欄位 `#txtVerify`，提交按鈕 `#btnNext`（「下一步」）
- CAPTCHA 通過後，收費資料載入到 `#ChgPanel` 內的表格

### 收費明細表格結構

每間園所最多 4 個年齡組（2~5 歲），每組含多個收費項目，每個項目有上下學期 × 半日/全日 共 4 個金額欄位。

| span ID 規則 | 對應 DB 欄位 | 範例 |
|------|-------------|------|
| `ChgListData_lblNowSYear{流水號}` | `school_year` | 114 |
| `ChgListData_lblAge{N}` | `age_group`（加 `歲` 後綴） | 5 → `5歲` |
| `ChgListData_GridView{N}_lblDGItem{N}_{row}` | `fee_item` | 學費 |
| `ChgListData_GridView{N}_lblPT{N}1_{row}` | `period` | 學期 |
| `ChgListData_GridView{N}_lblHUnit{N}1_{row}` | `half_day_1st` | 3,370 |
| `ChgListData_GridView{N}_lblFUnit{N}1_{row}` | `full_day_1st` | 5,000 |
| `ChgListData_GridView{N}_lblHUnit{N}2_{row}` | `half_day_2nd` | 3,370 |
| `ChgListData_GridView{N}_lblFUnit{N}2_{row}` | `full_day_2nd` | 5,000 |

爬蟲策略：按縣市分批（22 批）+ 跳過非營利園所。支援 `--city` 指定單一縣市。

---

## 常用 SQL 查詢

### 確認 location 座標資料

```sql
-- 統計有座標 / 無座標筆數
SELECT
  COUNT(*) FILTER (WHERE location IS NOT NULL) AS 已定位,
  COUNT(*) FILTER (WHERE location IS NULL)     AS 未定位,
  COUNT(*)                                     AS 總計
FROM preschools;

-- 查看座標內容（確認格式正確）
SELECT name, city, ST_AsText(location) AS 座標
FROM preschools
WHERE location IS NOT NULL
LIMIT 10;

-- 查看未定位的園所
SELECT name, city, address
FROM preschools
WHERE location IS NULL
LIMIT 20;
```

---

## Flutter App PostgREST 查詢模式（裁罰專區）

### 裁罰列表帶縣市/行政區篩選

縣市與行政區資料來自 `preschools` Join，必須使用 `!inner` 強制 INNER JOIN，否則 LEFT JOIN 無法真正過濾：

```
GET /rest/v1/penalties
  ?select=*,preschools!inner(id,name,city,area)
  &preschools.city=eq.台北市
  &preschools.area=in.(中山區,大安區)
  &order=penalty_date.desc
  &limit=20&offset=0
```

### 裁罰年份精確篩選（多年份）

多年份不使用範圍（避免包含中間年份），改用 `or(and(...),and(...))` 精確比對各年份：

```
GET /rest/v1/penalties
  ?select=*,preschools(id,name,city,area)
  &or=(and(penalty_date.gte.2024-01-01,penalty_date.lte.2024-12-31),and(penalty_date.gte.2026-01-01,penalty_date.lte.2026-12-31))
  &order=penalty_date.desc
  &limit=20&offset=0
```

單一年份直接用 `gte/lte` 即可（不需 `or`）：

```
&penalty_date=gte.2026-01-01&penalty_date=lte.2026-12-31
```

---

**下一步：**

1. 將 Supabase 金鑰加入 GitHub repo Secrets（手動操作，待補）
   - GitHub repo → Settings → Secrets and variables → Actions
   - 新增 `SUPABASE_URL`、`SUPABASE_SERVICE_KEY`

2. Android 位置權限（手動操作，待補）
   - `android/app/src/main/AndroidManifest.xml`
   - 加入 `<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />`

3. ✅ Flutter 篩選器已完成：搜尋頁 FilterBottomSheet + 裁罰專區 PenaltyFilterBottomSheet（含 API 篩選）

---

## Flutter App 開發進度（Phase 3）

> 最後更新：2026-06-05

| 項目 | 狀態 |
|------|------|
| 建立專案、目錄結構、套件設定 | ✅ 完成 |
| Dio + PostgREST 整合 | ✅ 完成 |
| Hive 本地快取（7 天過期） | ✅ 完成 |
| 首頁（最新裁罰 feed + 搜尋入口） | ✅ 完成 |
| 搜尋頁（typeahead + 多條件篩選） | ✅ 完成 |
| 園所詳情頁（基本資訊 + 裁罰紀錄） | ✅ 完成 |
| 地圖頁（flutter_map + OSM + 定位） | ✅ 完成 |
| 裁罰專區（全台最新列表） | ✅ 完成 |
| BottomNavigationBar 導航 | ✅ 完成 |
| 搜尋頁 FilterBottomSheet（縣市 Grid + 行政區連動 + 類型 Chip + iOS Toggle） | ✅ 完成（2026-06-10） |
| 裁罰專區 PenaltyFilterBottomSheet（縣市/行政區多選 + 年份精確多選） | ✅ 完成（2026-06-11） |
| 收費資訊 Section（學年度 Tab + 年齡組分區 + 半日/全日欄位，預設收起） | ✅ 完成（2026-06-26） |
| `.env` 金鑰填入 + 連線測試 | ✅ 完成（2026-06-05） |
