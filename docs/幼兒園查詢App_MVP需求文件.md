ㄕ# 幼兒園查詢 App — MVP 需求文件

> 版本：v1.9｜日期：2026-06-08｜狀態：Phase 3 Flutter App 開發中（UI Redesign 完成）

---

## 一、專案概述

### 1.1 專案目標

開發一款跨平台（iOS / Android）行動應用程式，整合全國教保資訊網的幼兒園資料，讓家長能快速查詢園所基本資訊、收費標準與裁罰紀錄，協助做出更安心的選擇。

### 1.2 核心價值

- 一站式查詢：園所資訊、收費、裁罰紀錄集中呈現
- 歷史紀錄保留：官方網站裁罰紀錄會到期下架，本 App 永久備份
- 地理搜尋：根據使用者位置，快速找到附近幼兒園
- 離線可用：已查詢過的資料本地快取，無網路時也能瀏覽

### 1.3 目標使用者

- 正在為孩子選擇幼兒園的家長
- 關注幼兒園安全與合規性的照顧者

---

## 二、資料來源

| 資料類型 | 來源 | 取得方式 | 更新頻率 |
|---------|------|---------|---------|
| 園所基本名錄（名稱、地址、電話） | data.gov.tw CSV（初始匯入）+ 全國教保資訊網 pubSearch.aspx（補建 + 定期更新） | CSV 下載 + Playwright 爬蟲 | CSV：手動（有更新時）；爬蟲：每季補建 / 每年全量 |
| 園所類型（公立/非營利/準公共/私立） | 全國教保資訊網 pubSearch.aspx | Playwright 爬蟲（`lblPub` + `lblStdPub` 判斷） | 由名錄爬蟲自動維護 |
| 裁罰紀錄（日期、違規法條、罰鍰金額、處分內容） | 全國教保資訊網（punishSearch.aspx） | Python 爬蟲抓取 | 每月（GitHub Actions） |
| 收費資訊（學年度、月費項目） | 全國教保資訊網（pubSearch.aspx） | Python 爬蟲抓取（含 CAPTCHA） | 每學期（手動） |
| 園所經緯度座標 | Google Maps Geocoding API | 初始匯入 + 增量更新 | 有新園所時（手動） |

> **資料來源說明**：全國教保資訊網（ap.ece.moe.edu.tw）是教育部直接維護的系統，學校申請立案即即時更新，覆蓋範圍包含職場互助服務中心等特殊類型。data.gov.tw CSV 是定期匯出的快照，可能落後數週至數月，且部分類型未收錄。實際執行策略：① 用 CSV 快速完成初始匯入（8,433 筆）；② 用 `preschool_scraper.py` 補建 CSV 未收錄的缺漏園所；③ 每月定期執行補建，確保名錄與官方同步。

### 2.1 爬蟲策略

#### 資料來源分工

| 來源 | 角色 | 提供的關鍵欄位 |
|------|------|--------------|
| data.gov.tw CSV | 初始建庫 | `code`（園所代碼，upsert 主鍵） |
| pubSearch.aspx 列表頁 | **主要維護來源** | 名稱、地址、電話、設立別（`lblPub`）、準公共（`lblStdPub`）、核定人數、裁罰情形 |

> CSV 唯一不可取代的優勢是 `code` 欄位。pubSearch 列表頁不顯示代碼（需進詳情頁才有），因此保留 CSV 做初始匯入。之後 pubSearch 為 single source of truth。

#### 園所類型判斷邏輯（2026-06-08 確立）

pubSearch 的「設立別」checkbox 與 `lblPub` 欄位有交叉問題：

| checkbox 勾選 | `lblPub` 回傳 | `lblStdPub` 回傳 | 實際類型 |
|--------------|--------------|-----------------|---------|
| 公立 `ckSPub0` | 公立 | 無 | 公立 |
| 非營利 `ckSPub2` | 非營利（多數）/ 私立（少數） | 無 | 非營利 |
| 準公共 `ckSPub3` | 私立 | `113-115 符合` 等 | 準公共 |
| 私立 `ckSPub1` | 私立 | 無 **或** `113-115 符合` | 私立 **或** 準公共（混在一起） |

因此 `preschool_scraper.py` 採用以下判斷順序：
1. `lblStdPub` ≠ `無` 且 ≠ 空 → `準公共`（同時存 `quasi_public_years`）
2. `lblPub` == `非營利` → `非營利`
3. 名稱含「非營利」 → `非營利`（兜底）
4. 其餘 → `lblPub` 原值（`公立` / `私立`）

> ⚠️ 部分職場互助教保服務中心設立別為「私立」且不在非營利 checkbox 中（如臺北市奇地、璽典、知心、多元教育），不可僅靠名稱判定。這類園所需靠 `fix-types`（checkbox 搜尋非營利）修正。

> ⚠️ `lblStdPub` 的值含 `\xa0`（不斷行空格），如 `113-115\xa0符合`，已統一替換為普通空格。

#### 執行流程

**初始建庫（只做一次）：**
```
① import-initial  → CSV 匯入（拿 code，type 先用 CSV 值）
② preschools-full → pubSearch 全量（修正 type + 填 quasi_public_years + 補建缺漏園所）
③ fix-types       → checkbox 搜尋修正 ① 殘留的錯誤 type（一次性）
④ penalties       → 爬裁罰紀錄
⑤ geocode-google  → 地址轉經緯度（放最後，確保所有園所都已入庫）
```

**定期維護：**

| 指令 | 頻率 | 觸發 | 說明 |
|------|------|------|------|
| `import` | 不定期 | 手動（CSV 有更新時） | 更新名錄，**不覆蓋 type** |
| `preschools` | 每季 | GitHub Actions | 補建新園所 + 更新既有園所 type/quasi_public_years |
| `preschools-full` | 每年 | 手動 | 全量更新（含 type 修正、狀態同步） |
| `penalties` | 每月 | GitHub Actions | 爬最新裁罰 |
| `fees` | 每年 | 手動 | 爬收費資訊（縣市分批 + 跳過非營利，含 CAPTCHA） |
| `geocode-google` | 有新園所時 | 手動 | 補齊新園所經緯度 |

#### 狀態變動處理（2026-06-08 規劃）

| 情境 | 偵測方式 | 處理 |
|------|---------|------|
| 園所歇業/停辦 | `preschools-full` 時不在 pubSearch 結果中 | 標記 `status='closed'`（§12.1 A1 待實作） |
| 私立 → 準公共 | `lblStdPub` 從「無」變為「符合」 | 自動更新 `type='準公共'` + `quasi_public_years` |
| 準公共資格取消 | `lblStdPub` 從「符合」變回「無」 | 自動更新 `type='私立'` + 清空 `quasi_public_years` |
| 非營利 → 私立（極少） | `lblPub` 變更 | 自動更新 |
| 園所改名 | pubSearch 名稱變更 | 用 `code` 比對（CSV 匯入的園所）或名稱比對（ZNEW 園所） |

#### 技術細節

- 使用 Python + Playwright 處理全國教保網的 ASP.NET WebForms 動態頁面
- 每次請求間隔 3-5 秒，避免對官方伺服器造成負擔
- 支援斷點續爬：記錄已完成的園所代碼，中斷後可從斷點繼續
- 使用 upsert 機制寫入資料庫，重複執行不產生重複資料
- 排程部署於 GitHub Actions
- 園所名稱三層比對策略（裁罰爬蟲用）：① 精確比對 → ② 人工對照表 `name_mapping.json` → ③ 去縣市前綴後模糊比對（ilike）
- 無限翻頁防護：比對前後兩頁名稱是否完全相同來偵測最後一頁
- `preschool_scraper.py` 直接從列表頁擷取，不需造訪詳情頁
- `penalty_scraper.py` 兩階段架構：翻完列表收集 URL → 逐一造訪詳情頁

**裁罰紀錄爬取流程（已驗證）：**

1. 空搜尋 `punishSearch.aspx` → 取得所有有裁罰紀錄的園所列表（GridView1，每頁 10 筆）
2. 解析每筆卡片的「檢視」連結 `<a id="GridView1_lbView_N">`，從 `onclick` 屬性正則取出 popup URL：`re.search(r"window\.open\('([^']+)'", onclick)`
3. 直接 `page.goto()` 導航至 `./dtl/punish_view.aspx?sch=加密ID`（不需 popup 攔截）
4. 解析詳情頁 7 欄表格：處分日期、處分時園名、裁處文號、處分依據、違反之規定、負責人/行為人、處分內容
5. 用「處分時園名」比對 DB 中的 preschool_id，寫入 penalties 表

**收費資訊爬取流程（已驗證）：**

1. 搜尋 `pubSearch.aspx` → 點擊「收費明細」連結觸發 inline modal（`setPopup()` 操作 `#ChgPanel`/`#divModal`，非新視窗）
2. 出現 CAPTCHA 圖形驗證碼 → 用 `ddddocr` 自動辨識（截圖 `#divModal img` → OCR → 填入 `#txtVerify` → 點 `#btnNext`）
3. 通過後收費資料載入 `#ChgPanel` 表格，欄位：收費項目、收費期間、半日班金額、全日班金額

---

## 三、技術棧

### 3.1 架構總覽

```
Python 爬蟲（Playwright）
    ↓ supabase-py 寫入
Supabase（PostgreSQL + PostGIS）
    ↓ 內建 PostgREST 自動產生 RESTful API
Flutter App（Dio 呼叫 API）
```

### 3.2 技術選型

| 層面 | 技術 | 選用理由 |
|-----|------|---------|
| 資料採集 | Python + Playwright | 處理 ASP.NET 動態表單、ViewState、PostBack |
| 資料庫 | Supabase（PostgreSQL + PostGIS） | SQL 查詢彈性、地理查詢、免費 500MB、零維運 |
| 後端 API | PostgREST（Supabase 內建） | 自動將資料表暴露為 RESTful API，不需自己寫後端 |
| 前端框架 | Flutter | 一套程式碼同時產出 iOS / Android |
| 地圖 | flutter_map + OpenStreetMap | 免費，不需 Google Maps API Key |
| 狀態管理 | Riverpod | 類型安全、易測試、社群推薦 |
| 網路請求 | Dio | 輕量、攔截器、錯誤處理完善，endpoint 數量少時優於 Retrofit |
| 本地快取 | Hive | 輕量 NoSQL，支援離線瀏覽已查詢資料 |
| 搜尋輸入 | flutter_typeahead | 園所名稱即時搜尋建議 |
| CAPTCHA 辨識 | ddddocr | 開源 OCR，專為中文網站驗證碼設計，首次測試即成功辨識 |
| 爬蟲排程 | GitHub Actions | 無需額外部署，程式碼在 repo 即可排程；私有 repo 500 min/月免費，單次爬蟲約 30–60 min，月跑一次完全在免費額度內 |

### 3.3 未採用但評估過的方案

| 方案 | 未採用原因 |
|-----|----------|
| Firebase Firestore | 不支援模糊搜尋、複合篩選需大量索引、地理查詢需 geohash 近似 |
| 自建 FastAPI 後端 | Supabase 內建 PostgREST 已滿足需求，省去開發與維護後端的成本 |
| Retrofit + Dio | App 的 API endpoint 不超過 10 個，單用 Dio 即可，省去 build_runner 設定 |
| Zeabur 部署爬蟲 | 適合長期運行的 Web 服務；爬蟲屬於非同步排程任務，用 GitHub Actions 更輕量，不需另外部署容器 |
| GCP Cloud Run Job | 設定複雜（需 Docker + Artifact Registry + IAM）；爬蟲執行頻率低，GitHub Actions 免設定成本 |
| Google Maps | 需要 API Key 且有費用，flutter_map + OSM 免費方案足夠 |

---

## 四、資料庫設計

### 4.1 資料表結構

#### preschools（園所基本資料）

| 欄位 | 型別 | 說明 |
|-----|------|------|
| id | uuid | 主鍵，自動產生 |
| code | varchar | 園所代碼（唯一索引，用於 upsert） |
| name | varchar | 園所名稱 |
| city | varchar | 縣市 |
| area | varchar | 鄉鎮市區 |
| type | varchar | 類型：公立 / 非營利 / 準公共 / 私立 |
| address | text | 地址 |
| phone | varchar | 電話 |
| principal | varchar | 負責人 |
| capacity | int | 核定人數 |
| quasi_public_years | varchar | 準公共合約學年（如 `113-115 符合`），非準公共為 NULL |
| permit_number | varchar | 設立許可文號 |
| permit_date | varchar | 核准設立日期 |
| license_number | varchar | 設立許可證號 |
| website | text | 園所網址 |
| location | geography(Point, 4326) | 經緯度（PostGIS） |
| status | varchar | 園所狀態：`active`（營運中，預設）/ `closed`（停業）/ `unknown`（未確認） |
| has_penalty | boolean | 是否有裁罰紀錄（查詢加速用） |
| penalty_count | int | 累計裁罰次數 |
| safety_level | varchar | 安全等級：`green`（無裁罰）/ `yellow`（其他類違規）/ `red`（不當對待或無資格），由爬蟲依 `violation_category` 自動計算 |
| created_at | timestamptz | 建立時間 |
| updated_at | timestamptz | 更新時間 |

#### penalties（裁罰紀錄）

| 欄位 | 型別 | 說明 |
|-----|------|------|
| id | uuid | 主鍵 |
| preschool_id | uuid | 外鍵 → preschools.id |
| penalty_date | date | 裁罰日期 |
| violation_law | text | 違規法條 |
| penalty_amount | int | 罰鍰金額（元） |
| penalty_type | varchar | 處分類型（罰鍰 / 減招 / 停招 / 廢止等） |
| description | text | 處分內容說明 |
| responsible_person | varchar | 負責人／行為人（2026-06-04 新增獨立欄位，供跨園警示查詢） |
| violation_category | varchar | 違規分類：不當對待幼兒 / 未具資格教保人員 / 超收幼兒 / 師生比未符規定 / 幼童專用車違規 / 行政與收費違規 / 其他違規（由爬蟲依關鍵字對照自動分類） |
| source_url | text | 原始來源網址 |
| created_at | timestamptz | 建立時間 |

#### fees（收費資訊）

| 欄位 | 型別 | 說明 |
|-----|------|------|
| id | uuid | 主鍵 |
| preschool_id | uuid | 外鍵 → preschools.id |
| school_year | varchar | 學年度（如 `114`） |
| age_group | varchar | 適用年齡（`5歲` / `4歲` / `3歲` / `2歲`） |
| fee_item | varchar | 收費項目（學費/雜費/材料費/活動費/午餐費/點心費/家長會費/全學期總收費等） |
| period | varchar | 收費期間（學期/月） |
| half_day_1st | int | 上學期半日班（月額或學期額） |
| full_day_1st | int | 上學期全日班 |
| half_day_2nd | int | 下學期半日班 |
| full_day_2nd | int | 下學期全日班 |
| created_at | timestamptz | 建立時間 |

> UNIQUE 約束：`(preschool_id, school_year, age_group, fee_item)`，同園所同學年同年齡同項目只能一筆，支援 upsert。
>
> 爬蟲策略：按縣市分批搜尋 + 跳過非營利園所（非營利無收費資料）。每間園所需通過 CAPTCHA 才能取得收費明細。
>
> 不採用「按園所類型分批」的原因：單批 2,000~3,000 筆連續 CAPTCHA 伺服器壓力大，中斷後需從該類型頭重跑，且依賴 type 正確性。縣市分批（22 批，每批 100~600 筆）粒度更細、可隨時中斷續爬、支援 `--city` 指定單一縣市。

#### evaluations（評鑑紀錄）（2026-06-10 新增）

| 欄位 | 型別 | 說明 |
|-----|------|------|
| id | uuid | 主鍵 |
| preschool_id | uuid | 外鍵 → preschools.id |
| school_year | varchar | 評鑑學年度 |
| eval_date | varchar | 評鑑日期 |
| result | varchar | 評鑑結果 |
| created_at | timestamptz | 建立時間 |

> UNIQUE 約束：`(preschool_id, school_year)`，同園所同學年只能一筆評鑑紀錄。
>
> 資料來源：pubSearch.aspx 列表頁巢狀 GridView11（`GridView1_GridView11_{N}_lblSYear_{M}` / `_lblDate_{M}` / `_lblResult_{M}`），由 preschool_scraper 一併擷取寫入。

### 4.2 索引規劃

| 索引 | 用途 |
|-----|------|
| preschools(code) UNIQUE | upsert 主鍵、防重複 |
| preschools(city, area) | 地區篩選 |
| preschools(type) | 類型篩選 |
| preschools(name) gin_trgm | 模糊搜尋（需啟用 pg_trgm 擴充） |
| preschools(location) GIST | 地理範圍查詢 |
| preschools(has_penalty) | 篩選有裁罰紀錄的園所 |
| penalties(preschool_id) | 查詢特定園所的裁罰紀錄 |
| penalties(penalty_date DESC) | 最新裁罰排序 |
| fees(preschool_id, school_year) | 查詢特定園所特定學年收費 |
| preschools(safety_level) | 依安全燈號篩選 |
| penalties(violation_category) | 依違規分類篩選裁罰 |

---

## 五、API 端點設計

Supabase PostgREST 自動產生，以下為 Flutter App 會呼叫的主要查詢：

| 功能 | HTTP 方法 | 端點 | 查詢參數 |
|-----|----------|------|---------|
| 搜尋園所 | GET | /rest/v1/preschools | ?name=ilike.*快樂*&city=eq.新北市&type=eq.準公共 |
| 附近園所 | POST | /rest/v1/rpc/nearby_preschools | { lat, lng, radius_km } |
| 園所詳情 | GET | /rest/v1/preschools | ?id=eq.{uuid}&select=*,penalties(*),fees(*) |
| 最新裁罰 | GET | /rest/v1/penalties | ?order=penalty_date.desc&limit=20 |
| 特定園所裁罰 | GET | /rest/v1/penalties | ?preschool_id=eq.{uuid}&order=penalty_date.desc |
| 特定園所收費 | GET | /rest/v1/fees | ?preschool_id=eq.{uuid}&school_year=eq.113 |
| 全台縣市列表 | GET | /rest/v1/rpc/get_distinct_cities | （無參數，回傳 22 縣市） |
| 負責人跨園查詢 | POST | /rest/v1/rpc/get_principal_penalty_summary | { principal_name, exclude_id } |
| 同負責人所有園所 | GET | /rest/v1/preschools | ?principal=eq.{姓名}&id=neq.{uuid}&select=id,name,type,has_penalty,penalty_count,status |
| 同地址歷史園所 | GET | /rest/v1/preschools | ?address=eq.{地址}&id=neq.{uuid}&select=id,name,type,has_penalty,penalty_count,status,principal |

### 5.1 自訂 RPC 函式

附近園所查詢需要建立 Supabase Database Function：

```sql
create or replace function nearby_preschools(
  lat double precision,
  lng double precision,
  radius_km double precision default 2
)
returns setof preschools as $$
  select *
  from preschools
  where ST_DWithin(
    location,
    ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography,
    radius_km * 1000
  )
  order by location <-> ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography
  limit 50;
$$ language sql stable;
```

### 5.2 負責人跨園查詢 RPC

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

---

## 六、Flutter App 功能規劃

### 6.1 MVP 頁面

| 頁面 | 功能描述 |
|-----|---------|
| 首頁 | 最新裁罰紀錄列表 + 快速搜尋入口 |
| 搜尋頁 | 依縣市/區、園所名稱、類型（公/私/非營利/準公共）多條件篩選 |
| 地圖頁 | 以使用者位置為中心顯示附近園所，可依類型篩選，點擊 Marker 顯示摘要卡片 |
| 園所詳情頁 | 基本資訊 + 收費 + 裁罰紀錄列表 |
| 裁罰專區 | 瀏覽全台最新裁罰紀錄，可依地區篩選 |

### 6.2 頁面導航

採用底部導航列（BottomNavigationBar），三個主要入口：

1. 首頁（最新裁罰 + 搜尋）
2. 地圖
3. 裁罰專區

園所詳情頁從搜尋結果或地圖 Marker 點擊進入。

### 6.3 離線策略

- 使用者查詢過的園所詳情自動快取至 Hive
- 離線時可瀏覽已快取的園所資料
- 快取設定 7 天過期，重新連線後自動更新

### 6.4 幼兒園畫面優化（規劃中）

> 2026-06-29 規劃。以下三項為 Phase 3 擴充功能，待托嬰中心整合完成後優先實作。

#### 6.4.1 安全燈號系統

依裁罰紀錄的違規分類，對每所幼兒園自動計算安全等級，以紅/黃/綠燈直覺呈現給家長。燈號完全由政府公開裁罰資料機械式計算，AI 不參與。

**燈號定義：**

| 燈號 | 條件 | DB 值 |
|------|------|-------|
| 🔴 紅燈 | 含「不當對待幼兒」或「未具資格教保人員」類裁罰 | `safety_level = 'red'` |
| 🟡 黃燈 | 僅含其他類裁罰（超收/師生比/幼童車/行政收費） | `safety_level = 'yellow'` |
| 🟢 綠燈 | 查無裁罰紀錄 | `safety_level = 'green'` |

**裁罰違規分類對照表（關鍵字優先序，順序即優先序）：**

| 分類 | 比對關鍵字（對 `description` 或 `violation_law` 全文比對） |
|------|----------------------------------------------------------|
| 不當對待幼兒 | 不當對待、體罰、凌虐、虐、性騷、性侵、不當管教、身心暴力 |
| 未具資格教保人員 | 未具教保服務人員資格、未具資格、不具教保、未取得教保服務人員資格、無教保服務人員資格 |
| 超收幼兒 | 超收、逾核定、超過核定招收、超額招收 |
| 師生比未符規定 | 師生比、照顧比、未依規定配置教保服務人員、編制 |
| 幼童專用車違規 | 幼童專用車、專用車、校車、超載、交通車 |
| 行政與收費違規 | 收費、退費、收退費、財務、未公開、帳冊、收取費用 |
| 其他違規 | （不符合以上任何關鍵字） |

**計算邏輯：** 裁罰爬蟲寫入每筆 `penalties` 時同步依上表填入 `violation_category`；更新 `penalty_count` / `has_penalty` 時一併更新 `preschools.safety_level`（取所有裁罰分類中最嚴重者：red > yellow > green）。

**UI 呈現：**
- 園所卡片（PreschoolCard）：在裁罰 badge 旁新增燈號圖示（🔴🟡🟢）
- FilterBottomSheet：新增「安全燈號」篩選（可多選 red/yellow/green）
- 詳情頁標頭：安全等級標籤，紅燈時加醒目警語

#### 6.4.2 裁罰分類標籤

詳情頁裁罰列表中，每筆裁罰顯示對應的違規分類 Badge，幫助家長快速辨識違規性質。

**Badge 規格：**
- 資料來源：`penalties.violation_category`（由爬蟲預先分類，Flutter 端直接讀取）
- 顏色：
  - 不當對待幼兒、未具資格教保人員 → `AppTheme.penaltyRed`（紅色）
  - 超收幼兒、師生比未符規定、幼童專用車違規 → `AppTheme.primary`（珊瑚橘）
  - 行政與收費違規、其他違規 → `AppTheme.textSecondary`（灰色）
- 位置：裁罰卡片的處分類型 badge（罰鍰/停招等）右側

#### 6.4.3 負責人跨園警示

若某所園所的登記負責人名下有其他幼兒園（無論是否有裁罰），於詳情頁一併揭示，協助家長辨識換牌風險。同一負責人更換園所名稱、在同地址另立新園，是幼兒園洗白裁罰紀錄的常見手法。

**A. 有裁罰警示（高優先，呼叫 RPC）：**
1. 呼叫 `get_principal_penalty_summary(principal_name, exclude_id)` RPC（見 §5.2）
2. 若 `count ≥ 1`，於詳情頁「基本資訊」Section 的負責人欄正下方顯示橘色警示：
   > ⚠️ 此負責人名下另有 N 間幼兒園有裁罰紀錄：XXX、YYY
3. 警示文字可點擊 → 跳轉至以 `principal = 負責人姓名` 篩選的搜尋結果頁

**B. 同負責人所有園所列表（含無裁罰）：**
1. 查詢：`GET /rest/v1/preschools?principal=eq.{姓名}&id=neq.{uuid}&select=id,name,type,has_penalty,penalty_count,status`
2. 若有結果，於警示下方列出，每筆顯示：園所名稱、類型標籤、裁罰 PenaltyBadge（無裁罰不顯示）、狀態（`status=closed` 標示灰字「已停辦」）
3. 已停辦的同負責人園所仍顯示（可能是前身），不隱藏

**共用規則：**
- 僅在 `principal` 非 NULL 時查詢
- 警示下方加免責灰字：「同名未必為同一人，請自行查證」
- 與 §6.4.4 同地址警示搭配：若同時符合同地址且同負責人，升為最高風險（紅色強警示）

#### 6.4.4 同地址歷史園所

同一地址曾出現過不同名稱的幼兒園（換牌），即使新園所無裁罰，家長亦有權知悉前身紀錄。

**顯示邏輯：**
1. 查詢：`GET /rest/v1/preschools?address=eq.{地址}&id=neq.{uuid}&select=id,name,type,has_penalty,penalty_count,status,principal`
2. 若有結果，於詳情頁底部新增「此地址其他園所」區塊
3. 每筆顯示：園所名稱、類型標籤、裁罰 PenaltyBadge、狀態標籤（已停辦 / 仍營運）

> MVP 先用 `address` 精確比對；`successor_id`（§12.1 E）為進階版，未來可支援同棟不同樓層的手動關聯。

**風險等級與顯示色彩：**

| 組合 | 顯示樣式 |
|------|---------|
| 同地址，對方無裁罰 | 灰色資訊區塊（透明度較低） |
| 同地址，對方有裁罰 | 橘色警示區塊 |
| 同地址 **且** 同負責人，對方有裁罰 | 🔴 紅色強警示：「同一負責人在此地址曾有裁罰紀錄」 |

**免責說明：** 區塊底部灰字「資料依教育部公開名錄地址比對，同地址可能為同棟不同樓層，請自行查證」

---

## 七、Flutter 專案結構

```
lib/
├── main.dart
├── app.dart                          # MaterialApp、路由、主題
├── core/
│   ├── constants/                    # API URL、快取 key 等常數
│   ├── theme/                        # 主題設定
│   └── utils/                        # 通用工具函式
├── data/
│   ├── datasources/
│   │   ├── remote/                   # Dio API 呼叫
│   │   └── local/                    # Hive 本地快取
│   ├── models/                       # 資料模型（fromJson / toJson）
│   └── repositories/                 # Repository 實作
├── domain/
│   ├── entities/                     # 純業務實體
│   └── repositories/                 # Repository 抽象介面
├── presentation/
│   ├── home/                         # 首頁
│   ├── search/                       # 搜尋頁
│   ├── map/                          # 地圖頁
│   ├── detail/                       # 園所詳情頁
│   ├── penalties/                    # 裁罰專區
│   └── widgets/                      # 共用 UI 元件
└── providers/                        # Riverpod providers
```

---

## 八、爬蟲專案結構

```
preschool-finder-crawler/
├── main.py                           # 執行入口（CLI 指令分派）
├── config.py                         # 環境變數（Supabase URL/Key、CSV URL）
├── requirements.txt
├── .env.example                      # 複製為 .env 後填入金鑰
├── importers/
│   ├── preschool_importer.py         # 園所名錄 CSV（data.gov.tw）→ Supabase
│   ├── geocode_importer.py           # Nominatim geocoding（已棄用）
│   └── geocode_google_importer.py    # Google Maps geocoding（處理 location IS NULL，可重複執行）
├── scrapers/
│   ├── penalty_scraper.py            # 裁罰紀錄爬蟲（空搜尋分頁 + onclick URL 導航）
│   ├── preschool_scraper.py          # 園所名錄補建爬蟲（pubSearch.aspx 列表頁直接擷取，不需詳情頁）
│   └── fee_scraper.py                # 收費資訊爬蟲（含 ddddocr CAPTCHA 自動辨識）
├── parsers/
│   └── penalty_parser.py             # punish_view.aspx 詳情頁 HTML 解析
├── db/
│   └── supabase_client.py            # Supabase 連線
├── utils/
│   ├── checkpoint.py                 # 斷點續爬（checkpoint.json）
│   └── rate_limiter.py               # 請求間隔控制
├── test_scraper.py                   # 頁面結構測試腳本
├── test_captcha.py                   # CAPTCHA OCR 測試腳本
└── screenshots/                      # 測試截圖輸出目錄
```

---

## 九、部署架構

| 元件 | 部署位置 | 費用 |
|-----|---------|------|
| Supabase（資料庫 + API） | Supabase Cloud（免費方案） | $0/月（500MB 資料庫、5GB 頻寬） |
| 爬蟲排程 | GitHub Actions | $0/月（私有 repo 500 min/月免費；單次 ≤60 min，每月執行一次完全免費） |
| Flutter App | Google Play / Apple App Store | 上架費用另計 |

### 9.1 環境變數

```
SUPABASE_URL=https://xxxx.supabase.co
SUPABASE_ANON_KEY=eyJxxxx...          # 前端用（RLS 限制讀取）
SUPABASE_SERVICE_KEY=eyJxxxx...       # 爬蟲用（完整寫入權限）
```

### 9.2 Supabase Row Level Security（RLS）

| 表 | 策略 |
|---|------|
| preschools | anon 可讀、service_role 可寫 |
| penalties | anon 可讀、service_role 可寫 |
| fees | anon 可讀、service_role 可寫 |

---

## 十、開發階段規劃

### Phase 1：基礎建設（第 1-2 週）✅

- [x] 建立 Supabase 專案，建立資料表與索引
- [x] 啟用 PostGIS 擴充、pg_trgm 擴充
- [x] 設定 RLS 策略
- [x] 建立 nearby_preschools RPC 函式
- [x] 匯入 data.gov.tw 園所名錄（基本資料）
- [x] Geocoding 園所座標（Google Maps API，成功 7,433 所，失敗 0）

### Phase 2：爬蟲開發（第 2-3 週）🔄 進行中

- [x] 頁面結構分析（punishSearch.aspx + pubSearch.aspx，已用 test_scraper.py 驗證）
- [x] CAPTCHA 解決方案驗證（ddddocr 自動辨識成功）
- [x] 實作斷點續爬與頻率控制
- [x] 開發裁罰紀錄爬蟲（程式碼完成）
- [x] 首次執行裁罰爬蟲（596 筆成功、17 筆 no_match、0 失敗）
- [x] 修正爬蟲效率問題（詳見 §12.1 C1，已完成）
- [x] 修正無限翻頁 bug（詳見 §12.1 C3，已完成）
- [x] 重跑裁罰爬蟲（2026-05-29 完成）：共 94 頁、931 筆園所處理、22 筆 no_match（不重複）、0 失敗
- [x] 驗證資料完整性（1,511 筆裁罰記錄、919 所有裁罰園所、統計欄位 0 異常）
- [x] 分析 22 筆 no_match：7 筆加入 name_mapping、5 筆停業、4 筆 DB 缺漏補建、6 筆職場互助永久 no_match（詳見 no_match_analysis.md）
- [x] 執行 preschool_scraper 補建缺漏園所（2026-06-02 完成）：共 691 頁、新增 204 筆、跳過 6,699 筆、0 失敗
- [x] 執行 geocode-google 補建新增園所座標（2026-06-04 完成，208 筆補齊）
- [x] 重跑裁罰爬蟲補抓 name_mapping 7 筆（2026-06-04 完成，菲曼伲 1 筆 + 中芸 5 筆寫入）
- [x] 修正裁罰爬蟲已知問題（2026-06-04 完成）：B2 模糊比對加縣市篩選、C2 detail page retry、D1 responsible_person 獨立欄位、D2 source_url 填入、E 臺/台正規化
- [x] 建立 GitHub Actions workflow（2026-06-04 完成）：`.github/workflows/crawl-penalties.yml`，每月 1 日自動執行
- [ ] 將 Supabase 金鑰加入 GitHub repo Secrets（手動操作，待補）
- [x] 開發收費資訊爬蟲（含 ddddocr CAPTCHA 辨識）
- [x] 收費爬蟲全量執行（22 縣市，2026-06-26 完成）：6,318 間成功、178,532 筆、CAPTCHA 失敗 0；覆蓋率：準公共 99.6%、公立 84.6%、私立 54.9%、非營利 0%（設計排除）；私立缺口為政府網站申報制度問題，非爬蟲遺漏

### Phase 3：Flutter App 開發（第 3-6 週）🔄 進行中

- [x] 建立專案結構（`/Users/alexander/Desktop/Speckit Project/preschool_finder`）、設定 Riverpod / Dio / Hive（2026-06-05 完成）
  - 架構：`data/` / `domain/` / `presentation/` / `providers/`，符合 §7 規格
  - 地圖套件改為 `flutter_map + OpenStreetMap`（免費，不需 API Key）
  - 網路：Dio 直接呼叫 Supabase PostgREST（不使用 supabase_flutter）
  - 本地快取：Hive，7 天過期，自動快取詳情頁
- [x] 首頁：最新裁罰 feed + 快速搜尋入口（2026-06-05 完成）
- [x] 搜尋頁：多條件篩選（縣市、有裁罰切換）+ `flutter_typeahead` 即時建議 + 300ms debounce（2026-06-05 完成）
- [x] 園所詳情頁：基本資訊 + 裁罰紀錄列表（2026-06-05 完成；「查看原始來源」連結已於 2026-06-29 移除，見下方修正）
- [x] 地圖頁：flutter_map + OSM + Marker（有裁罰=紅色，無裁罰=主色）+ 定位（2026-06-05 完成）
- [x] 裁罰專區：全台最新裁罰列表（下拉刷新）（2026-06-05 完成）
- [x] 離線快取邏輯（Hive，詳情頁自動快取，7 天過期）（2026-06-05 完成）
- [x] BottomNavigationBar 三標籤導航（首頁 / 地圖 / 裁罰專區）（2026-06-05 完成）
- [x] 填入 `.env` 真實 Supabase 金鑰，連線測試（2026-06-05 完成）
- [x] DB city 欄位資料清洗：移除爬蟲存入的 `[XX]` 縣市代碼前綴（如 `[01]新北市` → `新北市`），全台 22 縣市正規化（2026-06-05 完成）
- [x] 建立 `get_distinct_cities` RPC 函式（`SELECT DISTINCT city`，anon 可呼叫），解決 PostgREST 預設 1000 筆限制導致縣市列表不完整的問題（2026-06-05 完成）
- [x] 修正詳情頁 400 錯誤：`preschool_remote_datasource` 的 select 欄位 `district` 改為 DB 實際欄位名 `area`（2026-06-05 完成）
- [x] 修正 `PenaltyCard` 園所名稱 Row 溢位（加 `Expanded` + `overflow: TextOverflow.ellipsis`）（2026-06-05 完成）
- [x] UI 設計原型（HTML）完成：6 個畫面 + FilterBottomSheet（2026-06-08 完成）
  - 路徑：`docs/assets/preschool-finder-app-prototype.html`（主容器）+ `docs/assets/screens/01~06`
  - 畫面：Onboarding（3 頁滑動）/ 首頁 / 搜尋 / 園所詳情 / 地圖 / 裁罰專區
  - 色票確認：主色 #E8714A、背景 #FAF7F0、裁罰紅 #D94040、類型 4 色
  - FilterBottomSheet：縣市 4 欄網格（16 縣市）→ 鄉鎮市區連動 Chip、類型多選 Chip（帶顏色）、iOS 裁罰 Switch、清除/套用雙按鈕
- [x] Flutter UI 實作需求文件建立完成（2026-06-08）
  - 路徑：`docs/shared/flutter_ui_redesign.md`
  - 涵蓋：AppTheme 色票、SvgIcon / PenaltyBadge 元件、PreschoolCard、Bottom Nav、FilterBottomSheet、Onboarding、SearchPage 接入
- [x] 依原型更新 Flutter AppTheme（色票對齊原型，新增 `penaltyRed`/`border`/`inputBg`，AppBar 改白底深字，Card 改細邊框）（2026-06-08 完成）
- [x] 依原型強化 Flutter UI 元件（`SvgIcon`/`PenaltyBadge` 新增；`PreschoolCard` 改 Container + SVG 圖示 + 新 badge；Bottom Nav 改 SVG assets；TypeTag 色票自動對齊）（2026-06-08 完成）
- [x] 實作 Flutter FilterBottomSheet（22 縣市 + 行政區連動、類型多選 Chip 帶顏色、裁罰 Switch、清除/套用按鈕）（2026-06-08 完成）
- [x] Onboarding 引導頁（3 頁 PageView、dot 指示器、跳過/開始使用，`shared_preferences` 記錄首次開啟）（2026-06-08 完成）
- [x] 修正搜尋頁 400 錯誤：搜尋 filter 的 `district` 欄位名稱改為 DB 實際欄位 `area`（2026-06-08 完成）
- [x] 修正多類型篩選：`SearchFilter.types` 支援 `List<String>`，PostgREST 查詢改用 `in.(公立,私立)` 語法（2026-06-08 完成）
- [x] 園所詳情頁收費資訊 Section（2026-06-26 完成：學年度 Tab、年齡組分區、半日班/全日班欄位，預設收起）
- [x] Android 位置權限設定（`ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION` 寫入 `AndroidManifest.xml`）（2026-06-08 完成）
- [x] UI 對齊原型：園所詳情頁（`04-detail.html`）— 自訂 AppBar、SchoolHeader + TypeTag、BasicInfoCard（負責人/核定人數）、裁罰 Timeline（2026-06-10 完成）
- [x] UI 對齊原型：裁罰專區（`06-penalties.html`）— 無限捲動分頁（ConsumerStatefulWidget 累積列表）、裁罰類型 Badge 語意化顯示（罰鍰/減招/停招/廢止/撤銷/警告）（2026-06-10 完成）
- [x] 首頁裁罰卡片左側紅色邊框（`ClipRRect + IntrinsicHeight + Row` 模式，與裁罰專區卡片一致）（2026-06-10 完成）
- [x] DB 新增 `penalties.offset` 分頁支援（`penaltyListPageProvider` 分頁累積）（2026-06-10 完成）
- [x] UI 對齊原型：搜尋頁 FilterBottomSheet（`03-search.html`）— 縣市 4 欄 GridView、`AnimatedSize` 行政區連動 Chip、類型 Chip 帶 8px 彩色語意點、iOS 風格裁罰 Toggle、自訂清除/套用 Footer（2026-06-10 完成）
- [x] 裁罰專區篩選功能（`PenaltyFilterBottomSheet`）— 縣市+行政區多選 + 年份精確多選（近 3 年）、已套用篩選 Chip 列（地區紅色系 / 年份藍色系，× 可單獨移除）（2026-06-11 完成）
- [x] 裁罰專區篩選 PostgREST API 整合 — 縣市/行政區用 `preschools!inner` 嵌入篩選，多年份用 `or(and(penalty_date.gte,penalty_date.lte),...)` 精確比對（2026-06-11 完成）
- [x] 園所詳情頁收費資訊 Section（2026-06-26 完成：學年度 Tab、年齡組分區、半日班/全日班欄位，預設收起）
- [ ] 安全燈號系統（§6.4.1）：
  - [x] DB：`preschools.safety_level` 欄位 + `penalties.violation_category` 欄位（2026-06-29 完成）
  - [x] 索引：`preschools(safety_level)` + `penalties(violation_category)`（2026-06-29 完成）
  - [ ] 爬蟲：`penalty_scraper.py` 寫入時依關鍵字對照表填 `violation_category`，更新 `safety_level`
  - [ ] Flutter：`Preschool` entity 新增 `safetyLevel` 欄位；`Penalty` entity 新增 `violationCategory`
  - [ ] Flutter UI：`PreschoolCard` 燈號圖示、`FilterBottomSheet` 燈號篩選、詳情頁標頭燈號標籤
- [ ] 裁罰分類標籤（§6.4.2）：詳情頁每筆裁罰加 `violationCategory` Badge（依顏色語義）
- [ ] 負責人跨園警示（§6.4.3）：
  - [x] DB：`get_principal_penalty_summary` RPC + GRANT EXECUTE TO anon（2026-06-29 完成）
  - [ ] Flutter：詳情頁負責人欄 A. 有裁罰警示（RPC）+ B. 同負責人所有園所列表
- [ ] 同地址歷史園所（§6.4.4）：
  - [ ] Flutter：詳情頁底部「此地址其他園所」區塊，依風險等級顯示警示色彩（同地址+同負責人有裁罰 = 紅色）
- [x] 修正詳情頁快取資料不一致（2026-06-29）：`getById` 改網路優先（快取作離線後備）、`PreschoolLocalDataSource.get()` 無時間戳一律視為過期，清除舊版殘留髒快取。詳見 §12.3
- [x] 移除「查看原始裁罰公文」外連按鈕（2026-06-29）：全國教保網對 `punish_view.aspx` 深連有 `alert()+window.close()` 防護，手機端無法顯示，按鈕移除。裁罰內容 App 內已完整呈現，`source_url` 欄位保留於 DB。詳見 §12.3

### Phase 4：測試與上架（第 6-7 週）

- [ ] 功能測試、效能測試
- [ ] UI/UX 調整
- [ ] Google Play 上架
- [ ] Apple App Store 上架

---

## 十一、未來擴充（Post-MVP）

以下功能不在 MVP 範圍，待核心功能穩定後可逐步加入：

- 園所收藏 + 比較功能
- 裁罰紀錄推播通知（使用者關注的地區有新裁罰時推播）
- 完整離線模式（定期下載全部資料至本地）
- 深色模式
- 使用者評論 / 經驗分享（需要使用者認證系統）
- Web 版（Flutter Web）

### 評估後明確排除的資料來源

| 來源 | URL | 排除原因 |
|------|-----|---------|
| 未立案教保服務機構查詢 | `ap.ece.moe.edu.tw/webecems/unRUnitSearch.aspx` | 此頁為**安親班 / 補習班**（學齡兒童，小學以上）的未立案名單，非幼兒園。目標使用者與本 App（0~6 歲幼兒園家長）不同，加入會讓定位發散、混淆兩類截然不同的查詢需求。若未來擴充為安親班查詢，應獨立為新 App 或新分頁，而非混入現有幼兒園列表。（2026-06-30 評估）|

---

## 十二、風險與注意事項

| 風險 | 影響 | 應對措施 |
|-----|------|---------|
| 全國教保網改版或加強反爬機制 | 資料無法更新 | 爬蟲模組化設計，parser 與 scraper 分離，改版時只需調整 parser |
| 全國教保網 IP 封鎖 | 爬蟲無法執行 | 控制請求頻率（3-5 秒間隔）、使用 GitHub Actions 的動態 IP、必要時切換地區 |
| 收費頁面 CAPTCHA 驗證碼 | 收費資訊無法自動爬取 | ✅ 已驗證 ddddocr 可自動辨識；失敗時自動重試（最多 5 次）。詳見 §12.2 |
| ASP.NET WebForms 複雜互動 | onclick/PostBack/popup 機制難以自動化 | ✅ 已解決：裁罰頁用正則從 onclick 取出 URL 直接導航；收費頁用 inline modal 處理 |
| 教育部伺服器 SSL 憑證問題 | 連線失敗 | Playwright 使用 `--ignore-certificate-errors`；requests 使用 `verify=False` |
| Supabase 免費額度超限 | 服務中斷 | 監控用量、設定 alert、超限時評估升級至 Pro（$25/月） |
| 資料正確性 | 使用者信任度下降 | 標示資料來源與更新時間、提供回報錯誤機制 |
| 法律合規 | 版權或個資疑慮 | 資料來源均為政府公開資訊、App 中清楚標示來源、不爬取個人隱私資料 |

### 12.1 裁罰爬蟲已知問題清單（2026-05-28 首次執行後盤點）

> 第一次執行（2026-05-28）：596 筆成功，17 筆 no_match，0 失敗。
> 第二次執行（2026-05-29，修正效率 + 無限翻頁 bug 後）：94 頁、931 筆成功，22 筆 no_match（不重複），0 失敗。
> no_match 可分類：非營利/職場互助長名稱 ~10 筆、名錄未收錄或已停辦 ~8 筆、臺/台差異 ~2 筆、其他 ~2 筆。

#### A. 資料正確性

| 編號 | 問題 | 嚴重性 | 說明 | 處理階段 |
|------|------|--------|------|---------|
| B1 | upsert 衝突鍵可能吞資料 | 🔴 高 | `UNIQUE(preschool_id, penalty_date, penalty_type)` — 同一園所同日期同裁處文號若有多筆不同內容，後者覆蓋前者。需檢查實際資料是否存在此情況 | MVP |
| B2 | 模糊比對可能配對錯誤 | 🟡 中 | `ilike '%核心名稱%'` 取 `.limit(1)` — 不同縣市同名園所可能配對到錯的。應加上縣市篩選 `.eq("city", city)` | MVP |
| B3 | 「處分時園名」≠ 現在園名 | 🟡 中 | 園所可能已改名但未停辦，detail page 的名稱是處分當時的名稱，精確比對失敗。靠模糊比對兜底但不保證正確 | MVP |

#### B. 爬蟲穩定性

| 編號 | 問題 | 嚴重性 | 說明 | 處理階段 |
|------|------|--------|------|---------|
| C1 | 翻頁效率隨頁數遞減 | ✅ 已修正 | **2026-05-28 修正**：① list page 名稱改用 `GridView1_lblSchName_N` 精確擷取；② checkpoint 判斷移至 detail page 導航之前（跳過幾乎即時）；③ 加入頁碼進度記錄（`_page_N`），重啟時直接跳到上次完成頁；④ 翻頁改為直接 `click_next_page(page)`，不再重新搜尋 | — |
| C2 | detail page 導航失敗無重試 | 🟡 中 | `page.goto(url)` 逾時或 SSL 錯誤直接跳過，教育部伺服器不穩時可能大量失敗。應加 retry 1–2 次 | MVP |
| C3 | 「下一頁」按鈕 disabled 判斷 | ✅ 已修正 | **2026-05-29 修正**：ASP.NET 最後一頁按鈕仍在 DOM 未移除，改以比對前後兩頁 URL set 是否完全相同來偵測終止條件，避免無限循環 | — |
| C4 | 單一 page 物件共用 | ✅ 已改善 | 翻頁不再重新搜尋後，list page 狀態穩定；detail page 導航仍共用同一 page 物件，但 checkpoint 前置判斷減少了不必要的導航次數 | — |

#### C. DB / 資料模型

| 編號 | 問題 | 嚴重性 | 說明 | 處理階段 |
|------|------|--------|------|---------|
| D1 | `responsible_person` 埋在 description | 🟡 中 | 負責人資訊合併在 `description` 文字中，無法獨立查詢或顯示。應加獨立欄位 `responsible_person varchar` | MVP |
| D2 | `source_url` 永遠為空 | 🟢 低 | parser 回傳空字串，沒有把 detail page URL 帶入（2026-06-04 已填入）。⚠️ 後續發現該 URL 為防深連連結，App 端外連功能已於 2026-06-29 移除，欄位保留但不再於 App 顯示。詳見 §12.3 | MVP（外連已移除） |
| D3 | `penalty_count` 可能不一致 | 🟢 低 | 爬蟲中途失敗時，部分裁罰已寫入但 `update_penalty_stats` 未執行，重跑可修正 | v1.1 |

#### D. 名稱比對（no_match 分析）

首次執行 17 筆 no_match 可歸類為：

| 類型 | 範例 | 預估筆數 | 原因 | 處理方式 |
|------|------|---------|------|---------|
| 非營利園所名稱超長 | `臺北市瑠公非營利幼兒園（委託社團法人...）` | ~6 | 名錄可能用簡稱，或括號內容不同 | 加入 `name_mapping.json` |
| 職場互助教保服務中心 | `國防部...職場互助教保服務中心` | ~5 | data.gov.tw 名錄不收錄此類機構 | 建立 minimal 記錄（`status: unknown`） |
| 臺/台差異 | `臺北市私立凱斯幼兒園` | ~2 | 精確比對失敗，模糊比對未命中 | 名稱正規化（臺→台替換後重試） |
| 純粹未收錄 | 其他 | ~4 | 可能已停辦或名錄缺漏 | 建立 minimal 記錄（`status: unknown`） |

#### E. 資料模型擴充（已停辦 / 同地址園所）

| 欄位 | 說明 | 處理階段 |
|------|------|---------|
| `preschools.status` (`active` / `closed` / `unknown`) | 區分現存、停辦、未收錄園所 | ✅ 已加入（2026-06-09） |
| `preschools.successor_id` (uuid → preschools.id) | 停辦園所的「繼承者」（同地址新園所），支援「此地前身」查詢 | v1.2 |
| `penalties.responsible_person` (varchar) | 獨立儲存負責人/行為人，支援查詢和顯示 | MVP |

> **設計原則**：裁罰紀錄跟著「法人/名稱」走，不跟地址。B 園不繼承 A 園的裁罰紀錄。但 App 可透過 `successor_id` 顯示「此地前身為○○幼兒園，有 N 筆裁罰紀錄」。

### 12.2 收費爬蟲 CAPTCHA 診斷紀錄（2026-06-10）

#### 現象

新竹市首次爬取 163 間園所中 149 間 CAPTCHA 失敗（失敗率 91%），但前一批基隆市（108 間）和後一批嘉義市（74 間）辨識率均正常（失敗率 < 2%）。

#### 診斷過程

1. **抓取 CAPTCHA 樣本比較**：新竹市與基隆市的 CAPTCHA 圖片格式完全相同（130×40 px、英數字 5 碼混合、`ChgValidateCode.aspx` 產生），排除 CAPTCHA 升級的可能。

2. **ddddocr 辨識品質測試**：單獨對 10 張新竹市 CAPTCHA 進行 OCR，辨識率約 60-70%，與其他縣市一致，排除 OCR 能力問題。

3. **單校重複測試**（`debug_captcha_submit.py`）：對同一間園所重複提交 CAPTCHA，8 次中 5 次成功（62.5%）。但此結果具誤導性 — 同一 session 中重複點擊同一園所，ASP.NET 的 session 快取使其比多園所連續爬取快得多。

4. **多園所真實流程模擬**（`debug_captcha_realflow.py`）：**找到 root cause** — 點擊收費明細連結後，ASP.NET UpdatePanel 觸發 AJAX 更新，頁面顯示「資料載入中......」loading 指示器。此時 `page.wait_for_load_state("networkidle")` 已返回，但 CAPTCHA modal 的 `#divModal img` 元素雖存在（`count=1`）卻尚未 visible。原程式碼的固定等待 `wait_for_timeout(1500)` 不夠長，導致爬蟲在 modal 完全載入前就檢查圖片可見性，5 次嘗試中每次都因為 img 不 visible 而跳過，從未真正執行 OCR。

#### 結論

新竹市大量失敗的原因為 **ASP.NET UpdatePanel 載入競態條件（race condition）**：`page.wait_for_load_state("networkidle")` 在 UpdatePanel AJAX 回應完成前就返回，固定 1500ms 的等待時間不足以讓 CAPTCHA modal 完全渲染。基隆市和嘉義市成功是因為伺服器回應速度較快，1500ms 剛好足夠。

#### 修復方式

在 `fee_scraper.py` 中新增 `_wait_modal_ready()` 函式，取代原本的固定等待：

```python
def _wait_modal_ready(page, timeout_ms=8000) -> str:
    """每 200ms 輪詢，最長等 8 秒，直到 CAPTCHA 圖片 visible 或收費資料出現。
    networkidle 後不重複呼叫 _wait_ready，只做輕量 DOM 檢查。
    回傳: 'captcha' | 'data' | 'timeout'"""
```

- 每 200ms 檢查一次 `#divModal img` 是否 visible（CAPTCHA 出現）或 `#ChgPanel` 是否含收費資料
- 不在迴圈內重複呼叫 `_wait_ready()`（`networkidle` 後已足夠），避免每圈多花 15 秒 timeout
- 最長等待 8 秒，超時才放棄
- 快速城市（基隆市、嘉義市）約 200-600ms 即通過，慢速城市最多等 8 秒

#### 效能策略

**主策略（方案 B）— 快速輪詢**（目前使用）：
- `_wait_modal_ready()` 以 200ms 間隔、8 秒上限輪詢，一次跑完所有園所
- 快速城市不受影響，慢速城市自動等待
- 適用於大多數情境

**備案（方案 C）— 兩階段重跑**（方案 B 仍有大量失敗時啟用）：
- 第一輪：將 `_wait_modal_ready` timeout 設為 2 秒，快速掃過所有園所
- 第二輪：僅對 CAPTCHA 失敗的園所，切回 8 秒 timeout 重跑
- 犧牲少量操作成本（需跑兩次），換取第一輪最大速度

#### 其他輔助策略

| 策略 | 說明 |
|------|------|
| 控制請求頻率 | 每間園所間隔 1~2 秒（`rate_limiter.wait(1.0, 2.0)`），避免觸發伺服器限流 |
| 清 checkpoint 重跑 | 失敗園所移除 checkpoint key 後即可重新嘗試 |
| 5 次重試機制 | `MAX_CAPTCHA_ATTEMPTS = 5`，單間園所最多嘗試 5 次 CAPTCHA |

> **修復驗證**：2026-06-10 清 checkpoint 後重跑新竹市，148/163 成功（12 間非營利跳過），4,196 筆收費紀錄，**CAPTCHA 失敗 0 間**（修復前 149 間失敗）。

#### F. 修正優先順序

爬蟲完整執行完畢後，依以下順序處理：

| 優先序 | 編號 | 修正方式 | 難度 | 狀態 |
|--------|------|---------|------|------|
| 1 | B2 | 模糊比對加上縣市篩選 `.eq("city", city)` | 低 | ✅ 已完成（2026-06-04） |
| 2 | D1 | DB 加 `responsible_person` 欄位 + parser 輸出獨立欄位 | 低 | ✅ 已完成（2026-06-04） |
| 3 | D2 | scraper 傳 URL 給 parser，填入 `source_url` | 低 | ✅ 已完成（2026-06-04） |
| 4 | C2 | detail page 導航加 retry 1–2 次 | 低 | ✅ 已完成（2026-06-04） |
| 5 | E(臺/台) | `find_preschool_by_name` 加入臺→台替換後重試 | 低 | ✅ 已完成（2026-06-04） |
| 6 | B1 | 檢查實際資料是否有同日期同文號多筆，視情況改 insert + 衝突跳過 | 中 | 待處理 |
| 7 | C1 | list page 名稱精確擷取 + checkpoint 前置 + 頁碼進度記錄 + 直接翻頁 | 中 | ✅ 已完成（2026-05-28） |
| 8 | A1 | 加 `status` 欄位 + 為 no_match 自動建立 minimal 記錄 | 中 | ✅ status 已加入（2026-06-09），minimal 記錄待處理 |
| 9 | A2 | 加 `successor_id`，手動維護同地址關聯 | 高 | v1.2 |

#### G. 資料品質大整理（2026-06-29）

實際比對發現兩類系統性資料問題並修正（程式端均已防復發，詳見 `preschool-finder-crawler/CHANGELOG.md`）：

| 問題 | 規模 | 成因 | 修正 | 防復發 |
|------|------|------|------|--------|
| **地址格式不一致** | ~1,764 筆 | data.gov.tw 為完整地址（`[324]桃園市平鎮區…`）、pubSearch 為純街道；App 以「縣市+鄉鎮+address」串接 → 完整地址重複顯示 | 全表正規化為街道層級（去 `[郵遞]`+縣市+鄉鎮、留里鄰） | importer `normalize_address()` |
| **大小寫 code 重複** | 488 組 / 976 筆 | `upsert on_conflict=code` 把 `011XSZ`/`011xsz` 視為不同 code | 合併（保留大寫、搬裁罰/評鑑、coalesce）、全表 code 轉大寫 | importer `code.upper()` |
| **名稱掉字 `?`** | 30 組重複 + 8 筆孤兒 | data.gov.tw 對部分字（蔴/菓/坔/舘/廍/强…）匯出成 `?`，pubSearch 比對不上而另建 ZNEW 重複 | 合併重複 + 修正 6 筆孤兒（2 筆待確認） | `name_corrections.json`（code→正確名）+ importer |

> 關聯影響：**§6.4.4 同地址歷史園所**以 `address=eq.{地址}` 精確比對，地址格式統一後比對可靠度提升（先前完整/純街道兩種格式會導致同址比不上）。
>
> B3（處分時園名≠現名）、D（no_match 補建）此次一併處理：前後身/委託變更改以 `name_mapping.json` + `preschool_scraper` 反查維護，裁罰歸於現存後身園所。全表園所 8,665 → 8,145 筆。

---

### 12.2 園所類型分類錯誤（2026-06-08 發現）

#### 問題描述

App 篩選「非營利」或「準公共」類型時結果極少，經查 DB 現況：

| type | 筆數 |
|------|------|
| 私立 | 5,749 |
| 公立 | 2,888 |
| 非營利 | 4（嚴重偏少） |
| 準公共 | 0（完全缺失） |

#### 根本原因

`preschool_scraper.py` 從 `GridView1_lblPub_N` 讀取類型，但此欄位只儲存**立案類別**（公立/私立），不是**服務模式**：

| 服務模式 | 立案類別（`lblPub` 回傳值） | 正確分類 |
|---------|--------------------------|---------|
| 公立幼兒園 | `公立` | ✅ 正確 |
| 非營利幼兒園 | `公立`（在公有場地辦理） | ❌ 被錯分為「公立」 |
| 準公共幼兒園 | `私立`（私立園參加補貼計畫） | ❌ 被錯分為「私立」 |
| 私立幼兒園 | `私立` | ✅ 正確 |

進一步發現：pubSearch.aspx 搜尋表單有**設立別 checkbox**，可直接勾選類別搜尋：

| Checkbox ID | 對應類別 |
|-------------|---------|
| `ckSPub0` | 公立 |
| `ckSPub1` | 私立 |
| `ckSPub2` | 非營利 |
| `ckSPub3` | 準公共 |

同時，列表頁另有 `GridView1_lblStdPub_N` 欄位，顯示準公共合約學年（如 `113-115 符合`），非準公共顯示 `無`。

#### 關鍵發現：設立別（`lblPub`）的實際值

| 園所類型 | `lblPub` 值 | 備註 |
|---------|------------|------|
| 公立 | `公立` | — |
| 非營利 | `非營利`（多數）/ `私立`（少數） | 職場互助中心等名稱含「非營利」但設立別為「私立」 |
| 準公共 | `私立` | 準公共的設立別永遠是「私立」，需靠 `lblStdPub` 或 checkbox 搜尋區分 |
| 私立 | `私立` | — |

#### 修正方案

**修正腳本**：`fix_types.py`（`PycharmProjects/preschool-finder-crawler/`）

策略（利用 checkbox 精確篩選，各搜尋一次即可）：
1. 勾選 `ckSPub2`（非營利）搜尋 → 翻完所有頁收集名稱 → 批次更新 `type='非營利'`
2. 勾選 `ckSPub3`（準公共）搜尋 → 翻完所有頁收集名稱 → 批次更新 `type='準公共'` + 同步寫入 `quasi_public_years`（讀取 `GridView1_lblStdPub_N`）

**DB schema 變更（已套用 2026-06-08）：**
```sql
ALTER TABLE preschools ADD COLUMN IF NOT EXISTS quasi_public_years varchar;
-- 存放準公共合約學年（如 '113-115 符合'），非準公共為 NULL
```

#### 待辦（2026-06-09 執行）

- [ ] 執行 `.venv/bin/python fix_types.py`
- [ ] 確認非營利更新筆數合理（預估 300–600 筆）
- [ ] 確認準公共更新筆數合理（預估 2,000–3,000 筆）
- [ ] 確認 `quasi_public_years` 已正確寫入（抽查幾筆）
- [ ] 在此處填入最終 DB 類型分佈結果

---

### 12.3 詳情頁資料一致性 + 失效外連（2026-06-29 實機測試發現）

#### 問題 1：列表頁與詳情頁資料不一致

**現象**：同一園所，列表頁顯示清洗後的正確資料（名稱、地址、核定人數），詳情頁卻顯示資料清洗前的舊版本（亂碼名、含 `[508]` 郵遞區號的原始地址、核定人數空白）。

**根因**：
1. `PreschoolRepositoryImpl.getById()` 採「快取優先」：有快取就直接回傳、永不刷新，即使在有網路且 DB 已更新時也不抓最新。
2. `PreschoolLocalDataSource.get()` 僅在「有時間戳」時才檢查過期；舊版 App 寫入的快取無時間戳 → 永不過期 → 資料清洗（2026-06-09）前的髒資料長期殘留。

**修正**：
- `getById()` 改**網路優先**：有網路一律抓最新並更新快取，僅網路錯誤才落回快取（離線瀏覽）。
- `get()` 改為**無時間戳一律視為過期**（`int.tryParse(tsStr ?? '') ?? 0`），自動清除舊版殘留髒快取。

#### 問題 2：「查看原始裁罰公文」外連無法顯示

**現象**：點擊後顯示「請至全國教保資訊網查詢」訊息，看不到裁罰公文。

**根因**：全國教保網對裁罰詳情深連 `punish_view.aspx?sch=...` 設有防護，頁面含：
```html
<script>alert('有關幼兒園裁罰紀錄請至全國教保資訊網查詢，謝謝您！');window.close();</script>
```
桌面瀏覽器會擋 `window.close()`（按掉 alert 後表格仍在），但手機 in-app webview 與外部 Safari 都會執行 `window.close()` → 視窗被關，**手機端無解**。

**決策**：直接移除「查看原始裁罰公文」按鈕。裁罰完整內容（日期、文號、處分依據、違反規定、負責人、罰鍰）App 內已全部呈現，符合「官網下架、App 永久備份」的核心價值。DB `source_url` 欄位保留（不影響爬蟲），僅 App 端不再顯示外連。

> 對應 UI 清單：`docs/shared/flutter_ui_redesign.md` Task 19。

---

## 十三、UI/UX 設計規範與流程

### 13.1 視覺設計方向

- **風格基調**：暖色系、軟色調、可愛風格（面向家長使用者）
- **裁罰區塊例外**：裁罰相關內容切換為中性偏嚴肅色調（白底 + 紅色警示），與可愛風格區分

### 13.2 色彩系統

| Token | 色碼 | 用途 |
|-------|------|------|
| primary | `#E8714A` | 主要按鈕、導航列、品牌色（珊瑚橘） |
| primaryDark | `#D4643E` | 按壓態 |
| background | `#FAF7F0` | 頁面主背景（奶白） |
| card | `#FFFFFF` | 卡片、彈窗背景 |
| textPrimary | `#2D2523` | 主要內文 |
| textSecondary | `#8A7D75` | 輔助說明、佔位文字 |
| border | `#EDE8E0` | 卡片邊框、分隔線 |
| inputBg | `#F5F2EE` | 搜尋框背景 |
| error | `#FC5555` | 系統錯誤狀態 |
| penaltyRed | `#D94040` | 裁罰專用紅（與 error 語義區隔） |
| success | `#2AA328` | 成功提示 |

**類型標籤色：**

| 類型 | 顏色 | 理由 |
|------|------|------|
| 公立 | 綠色 | 公家機關正面印象 |
| 非營利 | 藍色 | 穩定可信 |
| 準公共 | 橘色 | 介於公私之間 |
| 私立 | 粉紫色 | 中性色，避免負面暗示（不用紅色，紅色保留給裁罰語義） |

### 13.3 字型規格

| 等級 | 大小 | 字重 | 使用場景 |
|------|------|------|---------|
| 標題 | 20px | 600 | 頁面標題、AppBar |
| 副標題 | 17px | 500 | 區塊標題（基本資訊、收費資訊） |
| 內文 | 15px | 400 | 卡片內容、列表文字 |
| 輔助 | 12px | 400 | 時間戳、Tag 文字、備註 |

建議字型：NotoSansTC（中文行動端可讀性佳）

### 13.4 使用者流程

**進入條件：不需登入即可使用全部功能。**

```
首次開啟
  ↓
Onboarding 引導頁（2-3 頁滑動介紹 App 功能）
  ↓
請求 App 權限（定位權限）
  ↓
進入首頁（最新裁罰 Feed + 快速搜尋入口）
```

**核心使用路徑：**

```
路徑 A：搜尋流程
首頁 → 點擊搜尋入口 → 搜尋頁（輸入關鍵字 / 篩選條件）
  → 結果列表（園所卡片）→ 點擊卡片 → 園所詳情頁（含裁罰紀錄）
  → 返回上一頁（回到結果列表）

路徑 B：地圖流程
底部導航 → 地圖頁（以使用者位置為中心）
  → 點擊 Marker → 摘要卡片（園所名稱 + 類型 + 裁罰 badge）
  → 再點擊卡片 → 進入園所詳情頁

路徑 C：裁罰瀏覽
底部導航 → 裁罰專區 → 裁罰紀錄列表（可依地區篩選）
  → 點擊紀錄 → 進入該園所詳情頁
```

### 13.5 狀態設計規範

| 狀態 | 處理方式 |
|------|---------|
| **空狀態（Empty）** | 顯示可愛風插圖 + 提示文字（如「沒有找到符合條件的幼兒園，試試其他關鍵字？」） |
| **載入中（Loading）** | Shimmer Skeleton（卡片形狀的灰色閃爍動畫，符合可愛風格） |
| **網路錯誤 / API 錯誤** | 跳出 Dialog 顯示錯誤訊息，提供「重試」按鈕 |
| **定位權限拒絕** | 地圖頁顯示預設位置（台北市），不 crash；顯示提示引導使用者開啟權限 |
| **首次使用** | 顯示 Onboarding 引導頁（滑動式，2-3 頁） |

### 13.6 互動規格

| 互動 | 規格 |
|------|------|
| **列表載入** | 無限捲動（滾到底部自動載入下一頁）+ 下拉刷新（重新整理資料），兩者並存 |
| **搜尋 Debounce** | 300ms（使用者停止輸入後 300ms 才發出查詢） |
| **地圖拖曳** | 拖曳結束後自動重新查詢附近園所 |
| **頁面轉場** | Slide（由右向左滑入）|
| **篩選器** | Bottom Sheet（底部彈出），寬度 = 螢幕寬度，中文篩選條件一目了然 |
| **最小觸控區域** | 48×48 px |

### 13.7 元件設計規範

#### 園所卡片（PreschoolCard）

出現位置：搜尋結果列表、首頁 Feed、地圖摘要卡片

```
┌─────────────────────────────────┐
│ [公立]  快樂幼兒園        🔴 2  │  ← 類型 Tag（帶顏色）+ 名稱 + 裁罰 badge（紅色圓形 + 次數）
│ 新北市板橋區中山路一段 100 號   │  ← 地址
│ (02) 2968-xxxx                  │  ← 電話
│ 核定 120 人                     │  ← 容量
└─────────────────────────────────┘
```

- 無裁罰時不顯示 badge（不顯示「0」）
- 卡片圓角 12px，帶柔和陰影
- 點擊整張卡片進入詳情頁

#### 園所詳情頁（PreschoolDetailPage）

```
┌─────────────────────────────────┐
│ ← 返回          快樂幼兒園      │  ← AppBar
├─────────────────────────────────┤
│ 📍 基本資訊                     │  ← Section 1：固定顯示
│   類型：[公立]                  │
│   地址：新北市板橋區...         │
│   電話：(02) 2968-xxxx         │
│   負責人：王○○                 │
│   核定人數：120 人              │
├─────────────────────────────────┤
│ 💰 收費資訊（113 學年度）  ▼    │  ← Section 2：可折疊，可切換學年度
│   月費：2,500 元                │
│   雜費：1,200 元                │
│   午餐費：800 元                │
├─────────────────────────────────┤
│ ⚠️ 裁罰紀錄（2 筆）            │  ← Section 3：中性偏嚴肅色調（白底 + 紅色警示）
│ ┌─────────────────────────────┐ │
│ │ 2024-03-15                  │ │
│ │ 罰鍰 60,000 元              │ │
│ │ 違反幼照法第 XX 條          │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 2023-11-20                  │ │
│ │ 減招 10 人                  │ │
│ │ 違反幼照法第 XX 條          │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ 資料來源：全國教保資訊網        │  ← 資料來源標示 + 最後更新時間
│ 最後更新：2026-05-20            │
└─────────────────────────────────┘
```

- 裁罰紀錄以時間軸列表呈現，最新在最上面
- 裁罰區塊視覺風格切換為白底 + 紅色標記，與整體可愛風格區分

#### 裁罰 Badge

- 紅色圓形，顯示裁罰次數（白色數字）
- 無裁罰時完全隱藏
- 出現位置：園所卡片右上角、地圖 Marker 上方

#### 類型標籤（TypeTag）

- 圓角膠囊形狀（border-radius: 12px）
- 帶淡色背景 + 深色文字（如公立：淡綠底 + 深綠字）
- 大小：12px 字型、水平 padding 8px、垂直 padding 2px

#### 篩選器（FilterBottomSheet）

- 從底部彈出，寬度 = 螢幕寬度
- 篩選項目：縣市 → 鄉鎮市區（連動）、園所類型（多選 Chip）、是否有裁罰紀錄（Switch）
- 底部固定「套用」+「清除」按鈕

### 13.8 無障礙設計（MVP 最小程度）

- 所有圖片與圖示提供 semanticLabel
- 最小觸控區域 48×48 px
- 色彩對比度 ≥ 4.5:1（WCAG AA）
- 支援系統字型縮放（不鎖定字型大小）

### 13.9 設計工具與工作流

#### 工具選型

| 工具 | 定位 | 費用 | 輸出格式 |
|-----|------|------|---------|
| **Open Design**（主要） | Claude Design 開源替代品，mobile-app skill 帶 iPhone 15 Pro 外殼原型 | 免費，Apache-2.0 | HTML / PDF / ZIP |
| **Claude Design**（備選） | Anthropic 官方對話式設計工具，可直接傳送至 Claude Code | 付費，雲端 | HTML / PDF / PPTX / ZIP |
| **Claude Code** | Flutter 程式碼生成，接收設計截圖後逐頁輸出 Widget | — | Flutter .dart |

選用 Open Design 的理由：
- 免費、開源，可本地部署
- 內建 `mobile-app` skill，有畫素級 iPhone 15 Pro / Pixel 外殼
- 內建 Supabase Design System，與本專案後端一致
- 支援自動偵測本機 Claude Code CLI 並直接協作

#### 設計 → 開發工作流

```
Open Design（mobile-app skill）
  ↓ 輸入：頁面需求描述 + 本文件的視覺設計規範
  ↓ 產出：帶 iPhone 15 Pro 外殼的 HTML 原型（沙盒 iframe 預覽）
  ↓ 確認設計、下載截圖
Claude Code
  ↓ 輸入：設計截圖 + 本文件的元件規範與互動規格
  ↓ 產出：Flutter Widget 程式碼（寫入 lib/presentation/）
Flutter App
```

**接軌方式 A：截圖 → Claude Code（建議，最可控）**
1. Open Design 產出每個頁面的 HTML 原型
2. 確認設計滿意後，對頁面截圖
3. 截圖 + 需求規格交給 Claude Code
4. Claude Code 生成對應的 Flutter Widget

**接軌方式 B：Open Design 直接呼叫 Claude Code agent（最自動）**
- Open Design 偵測本機 Claude Code CLI 後，可在 prompt 中指定輸出 Flutter 程式碼
- 需在 prompt 明確指定「輸出 Flutter，寫入 lib/presentation/xxx/」

### 13.10 Open Design 製作步驟與指令

#### 步驟 1：安裝 Open Design

```bash
# 從 GitHub clone
git clone https://github.com/nexu-io/open-design.git
cd open-design

# 安裝依賴
pnpm install

# 啟動（本地開發模式，含 daemon + web）
pnpm tools-dev start
```

或直接從 https://open-design.ai/ 下載桌面版安裝包（macOS / Windows）。

#### 步驟 2：選擇 Skill 與 Design System

- **Skill**：選擇 `mobile-app`（帶 iPhone 15 Pro 外殼的 App 螢幕原型）
- **Design System**：可選 Supabase 內建系統，或讓 Open Design 自動生成暖色系
- **視覺方向**：在方向選擇器中選擇 `Warm Soft`（暖色柔和風格）

#### 步驟 3：逐頁生成原型

按以下順序輸入 prompt，每次生成一個頁面：

**頁面 1 — Onboarding 引導頁：**
```
設計一個幼兒園查詢 App 的 Onboarding 引導頁，3 頁滑動式：
- 第 1 頁：搜尋附近幼兒園（地圖圖示）
- 第 2 頁：查看收費與裁罰紀錄（盾牌圖示）
- 第 3 頁：資料離線可用（雲端圖示）
風格：暖色系、可愛、面向家長
底部有跳過按鈕和頁面指示點
最後一頁有「開始使用」按鈕
```

**頁面 2 — 首頁：**
```
設計幼兒園查詢 App 的首頁，包含：
- 頂部：App Logo + 搜尋入口（點擊跳轉搜尋頁）
- 中間：最新裁罰紀錄 Feed（卡片列表，每張卡片顯示園所名稱、裁罰日期、處分類型、罰鍰金額）
- 裁罰卡片的視覺風格偏嚴肅（白底 + 紅色標記），與整體暖色可愛風格區分
- 底部導航列：首頁（選中）、地圖、裁罰專區
風格：暖色系可愛風格，但裁罰區塊要中性嚴肅
```

**頁面 3 — 搜尋頁：**
```
設計幼兒園查詢 App 的搜尋頁，包含：
- 頂部：搜尋輸入框（支援即時搜尋建議）
- 搜尋框下方：篩選 Chip（縣市、類型），點擊彈出 Bottom Sheet 篩選器
- 結果列表：園所卡片，每張包含：
  · 左上角：類型標籤（公立綠/非營利藍/準公共橘/私立粉紫）
  · 右上角：裁罰 badge（紅色圓形+次數，無裁罰不顯示）
  · 園所名稱、地址、電話、核定人數
- 列表支援無限捲動
風格：暖色系可愛，卡片圓角 12px 柔和陰影
```

**頁面 4 — 園所詳情頁：**
```
設計幼兒園查詢 App 的園所詳情頁，包含：
- AppBar：返回按鈕 + 園所名稱
- Section 1 基本資訊：類型標籤、地址、電話、負責人、核定人數
- Section 2 收費資訊：可折疊卡片，顯示學年度、月費/雜費/午餐費
- Section 3 裁罰紀錄：時間軸列表，每筆顯示日期、處分類型、金額、違規法條
  · 裁罰區塊切換為白底 + 紅色標記的嚴肅風格
  · 無裁罰時顯示「無裁罰紀錄」提示
- 底部：資料來源標示 + 最後更新時間
風格：整體暖色可愛，裁罰區塊中性嚴肅
```

**頁面 5 — 地圖頁：**
```
設計幼兒園查詢 App 的地圖頁，包含：
- 全螢幕地圖（flutter_map + OpenStreetMap 風格）
- Marker 樣式：圓形圖釘，有裁罰的 Marker 帶紅色 badge
- 點擊 Marker 底部彈出摘要卡片（園所名稱 + 類型標籤 + 裁罰 badge + 地址）
- 點擊摘要卡片進入詳情頁
- 地圖上方：類型篩選 Chip（可多選）
- 底部導航列：首頁、地圖（選中）、裁罰專區
風格：地圖本身清晰，UI 元素暖色可愛
```

**頁面 6 — 裁罰專區：**
```
設計幼兒園查詢 App 的裁罰專區頁面，包含：
- 頂部：標題「裁罰紀錄」+ 地區篩選（點擊彈出 Bottom Sheet 選擇縣市/區）
- 裁罰紀錄列表，每筆包含：園所名稱、裁罰日期、處分類型、罰鍰金額
- 列表支援無限捲動 + 下拉刷新
- 底部導航列：首頁、地圖、裁罰專區（選中）
風格：此頁整體偏中性嚴肅（白底 + 紅色標記），因為全頁都是裁罰內容
```

**頁面 7 — Bottom Sheet 篩選器：**
```
設計幼兒園查詢 App 的篩選器 Bottom Sheet，包含：
- 從底部彈出，寬度 = 螢幕寬度，高度約螢幕 60%
- 篩選項目：
  · 縣市（下拉選單）→ 鄉鎮市區（連動下拉選單）
  · 園所類型（多選 Chip：公立/非營利/準公共/私立，帶對應顏色）
  · 是否有裁罰紀錄（Switch 開關）
- 底部固定兩個按鈕：「清除全部」（左）+「套用篩選」（右，主色按鈕）
風格：暖色系，圓角元件
```

#### 步驟 4：確認與匯出

1. 在 Open Design 的沙盒預覽中逐頁檢視
2. 透過內嵌註解微調細節（如「這個按鈕再大一點」、「間距再寬一些」）
3. 滿意後下載為 HTML / ZIP
4. 對每個頁面截圖，準備交給 Claude Code 生成 Flutter 程式碼

#### 步驟 5：設計 → Flutter 程式碼

```bash
# 在 Claude Code 中，將截圖路徑與需求文件一起提供：
# 「照這張截圖 + 需求文件第十三章的元件規範，生成 Flutter 搜尋頁 Widget」
```

### 13.11 各頁面設計順序

| 優先序 | 頁面 | Open Design Skill | 設計重點 | 狀態 |
|-------|------|-------------------|---------|------|
| 1 | Onboarding 引導頁 | mobile-onboarding | 3 頁滑動 + 權限請求 | ✅ 完成 |
| 2 | 搜尋頁 | mobile-app | 篩選 UI、搜尋框、結果卡片列表 | ✅ 完成 |
| 3 | 園所詳情頁 | mobile-app | 基本資訊 + 收費折疊 + 裁罰時間軸 | ✅ 完成 |
| 4 | 首頁 | mobile-app | 最新裁罰 Feed + 搜尋入口 | ✅ 完成 |
| 5 | 地圖頁 | mobile-app | Marker 樣式、摘要卡片 | ✅ 完成 |
| 6 | 裁罰專區 | mobile-app | 裁罰列表 + 地區篩選 | ✅ 完成 |
| 7 | 篩選器 Bottom Sheet | mobile-app | 連動下拉、多選 Chip、套用按鈕 | ✅ 完成（內嵌於 03-search.html）|

---

## 十四、預估成本

| 項目 | 月費 | 備註 |
|-----|------|------|
| Supabase 免費方案 | $0 | 500MB 資料庫、5GB 頻寬、50,000 MAU |
| GitHub Actions | $0 | 私有 repo 500 min/月免費，每月跑一次爬蟲完全在免費額度內 |
| OpenStreetMap 地圖 | $0 | 開源免費 |
| Google Play 上架 | $25（一次性） | 開發者帳號註冊費 |
| Apple Developer | $99/年 | 開發者帳號年費 |
| **合計（初期月費）** | **$0** | 上架費用為一次性 / 年費 |
