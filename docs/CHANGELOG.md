# CHANGELOG

本檔記錄爬蟲程式與 Supabase 資料庫的重要變更。日期格式 YYYY-MM-DD。

---

## 2026-06-29 — 資料品質大整理 + 防復發

### 資料庫修正（migrations 見 `db/migrations/`）

- **補回 DELETE 權限**（`0001`）：`service_role` 原缺 `preschools` / `penalties` 的 DELETE（僅 `evaluations` 有），去重作業受阻。已 `GRANT DELETE`。
- **地址格式統一**（`0002`）：`address` 原有兩種格式並存——data.gov.tw 完整地址（`[324]桃園市平鎮區…`，約 1,764 筆）與 pubSearch 純街道。App 以「縣市+鄉鎮+address」串接顯示，完整地址會重複成「桃園市平鎮區桃園市平鎮區…」。已正規化全部為「街道層級」（去開頭 `[郵遞區號]`+縣市+鄉鎮，保留里鄰）。
- **大小寫 code 重複合併**（`0003`）：`upsert on_conflict=code` 把 `011XSZ`/`011xsz` 視為不同 code，造成 **488 組重複（976 筆）**。已合併（保留大寫 code、搬移裁罰/評鑑、`coalesce` 補齊空欄、刪 488 筆），並將全表 code 統一大寫。
- **掉字（`?`）名稱重複合併**：data.gov.tw 對部分字（蔴/菓/坔/舘/廍/伲/强…）匯出成半形 `?`，pubSearch 爬蟲比對不上而另建 ZNEW/Z 暫碼，形成 **30 組重複**。已合併（保留真碼、改正名、搬移裁罰/評鑑）。
- **掉字孤兒修正**：8 筆無重複、僅名稱含 `?` 的記錄，已查證修正 6 筆（芝蔴街×2、菓林分班、坔頭港國小、公舘國小、廍子分班），2 筆待確認（`131X9K` ?心、`541X1S` 普立?，研判已停辦）。
- **個案修正**：
  - `臺南市私立永康芝蔴街幼兒園`（`111Y10`）：名稱掉字 `芝?街`→`芝蔴街`、status→`closed`、補核定 150、補掛 1 筆裁罰。
  - `國防部資通電軍指揮部平安新村職場互助教保服務中心`（新增 `ZNEW0230`）：自請停辦，補建（status=`closed`）+ 補掛 6 筆裁罰（合計 302 萬）。確認與「崇德隆盛」非同一所。
  - `中芸非營利`：前後身去重（保留真碼 `121K1Z`、改名為現委託「蒙特梭利」、刪暫碼 `ZNEW0229`）。
  - `双葉/凱斯/唯崧`：確認為前後身，裁罰歸於後身（孩子國茁悅/美蒂思/采萌），補 name_mapping。

### 程式變更

- `importers/preschool_importer.py`：
  - 新增 `normalize_address()`——匯入時即統一地址格式（防 `import` 復發完整地址）。
  - 新增掉字修正：依 `name_corrections.json`（code→正確名）修正 data.gov.tw 掉字名稱。
  - code 一律 `.upper()`——防大小寫重複復發。
- `scrapers/preschool_scraper.py`：`_existing_by_name` 經 `name_mapping.json` 反查既有（前身/舊委託）記錄，並把名稱同步為 pubSearch 現行名（pubSearch 為主），避免委託變更/前後身再產生 ZNEW 重複。
- `scrapers/penalty_scraper.py`：每次執行於 `no_match_schools.txt` 寫入日期分隔線（區分批次）。
- `.github/workflows/crawl-penalties.yml`：執行前 `rm -f checkpoint.json`，確保每月全量重爬。

### 新增 / 維護檔案

- `name_corrections.json`（新增，37 筆）：data.gov.tw 掉字名稱修正對照，importer 讀取。**需納入版控**。
- `name_mapping.json`：新增平安新村、双葉/凱斯/唯崧；修正中芸方向（愛與關懷→蒙特梭利）。共 11 筆。
- `no_match_analysis.md`：更新第一/二/四節，新增第七節（掉字與重複）。
- `.gitignore`：新增 `checkpoint.json`、`no_match_schools.txt`、`*.log`、`scratchpad*`、`docs/` 等執行期/同步產物。

### 統計

- 全表園所：8,665 → **8,145 筆**（去除 488 大小寫重複 + 31 掉字重複等）。
- 大小寫重複、掉字重複：歸零。

### 待辦

- `131X9K`、`541X1S` 兩筆掉字孤兒待補正確字（缺權威來源）。
- 將 Supabase 金鑰加入 GitHub repo Secrets（GitHub Actions 排程需要）。
