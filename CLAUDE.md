# 幼兒園查詢 App

@AGENTS.md

## Claude Code 專屬補充

### .claude/rules/ 自動載入
Claude Code 啟動時自動載入 `.claude/rules/` 下所有規則檔，請務必遵守其中的 `api.md` (PostgREST), `architecture.md`, `colors.md` 規範。

### 任務路由 (Skill 概念)

| 情境 | 動作 |
|------|------|
| 新增/修改 UI 頁面 | 讀對應原型 HTML → 確認規格 → 實作 → 更新 `docs/shared/flutter_ui_redesign.md` |
| 提交前品質確認 | 執行 `flutter analyze` 並進行自我 code review |

### 常用 Skill 關鍵字
- `doc-update`: 修改功能後更新 `docs/shared/flutter_ui_redesign.md` 驗收清單。
- `requirements`: 遇到需求模糊時，應先讀取 `docs/幼兒園查詢App_MVP需求文件.md`。

## 文件索引

| 文件 | 內容 |
|---|---|
| `docs/幼兒園查詢App_MVP需求文件.md` | 功能需求與業務邏輯 |
| `docs/幼兒園查詢App_Supabase設定紀錄.md` | DB Schema 與 RLS 設定 |
| `docs/shared/flutter_ui_redesign.md` | UI 重新設計任務清單與規範 |
| `docs/assets/screens/` | UI 設計原型 HTML |

