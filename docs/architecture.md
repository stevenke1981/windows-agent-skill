# Windows Agent Suite — 架構說明

## 設計目標

整合 7 個頂尖 Windows 自動化開源專案，為 Claude Code 提供統一的 Windows Agent Skill 套件。

## 層次架構

```
L3 Master   skills/windows-agent/     Claude 入口點，路由至子 Skill
L2 Skills   skills/*/                 各領域 SKILL.md（無引擎邏輯）
L1 Glue     lib/                      統一 API 適配層（我們的程式碼）
L0 Engines  engines/                  Fork/Submodule 原始來源
```

**核心不變量：** Skills 不直接 import Engines，一律透過 `lib/` 的 CLI 入口呼叫。

## 整合來源與歸屬

| 來源 | License | 整合方式 | 貢獻 |
|------|---------|----------|------|
| [Windows-Use](https://github.com/CursorTouch/Windows-Use) | MIT | Fork → `engines/uia-python/` | UIA 元素操作、截圖、點擊/輸入 |
| [WinClaw](https://github.com/itc-ou-shigou/winclaw) | MIT | 萃取模式 → `skills/com-automation/` | COM Automation 配方 |
| [microsoft/skills](https://github.com/microsoft/skills) | MIT | Schema 引用 → `docs/skill-md-schema.md` | 官方 SKILL.md 格式 |
| [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills) | MIT | 分類法 → `docs/skill-taxonomy.md` | Skill 分類體系 |
| [PowerShell Patterns](https://github.com/athility/krashitos-ai-os-portfolio) | MIT | 合併 → `skills/powershell-patterns/` | PS 錯誤處理、慣用寫法 |
| [PowerSkills](https://github.com/aloth/PowerSkills) | MIT | Submodule → `engines/powerskills/` | PS 自動化工具包 |
| [cua_skill](https://github.com/microsoft/cua_skill) | MIT | Fork → `engines/cua-loop/` | 感知-推理-行動迴圈 |

## 架構決策記錄（ADR）

### ADR-001：Engines 作為 Submodule，不 Vendor 程式碼
- **決定：** 使用 git submodule 追蹤 Fork 的 engines
- **理由：** 保留上游更新路徑；明確歸屬；儲存庫較小
- **取捨：** 貢獻者需 `git submodule update --init`

### ADR-002：雙執行時（Python + PowerShell），非單一
- **決定：** GUI/Vision → Python；系統/COM → PowerShell
- **理由：** 各自使用最佳工具；PS 遠端與 DSC 生態系成熟
- **取捨：** 需安裝兩套執行環境

### ADR-003：破壞性動詞預設乾跑
- **決定：** Remove、Stop、Restart 等動詞預設 `-WhatIf`
- **理由：** Agent 驅動執行時安全優先；符合 Claude Code 權限模型
- **取捨：** 互動式用戶需額外確認步驟

## 目錄結構

```
D:\windows\
├── SKILL.md                          # Master Skill 入口
├── README.md
├── .gitignore
├── .gitmodules
│
├── skills/                           # Claude Code Skills（產品）
│   ├── windows-agent/                # 主路由器
│   ├── gui-automation/               # UIA + 截圖迴圈
│   ├── powershell-patterns/          # PS 慣用模式
│   ├── com-automation/               # Office COM
│   ├── winrm-remoting/               # 遠端執行
│   ├── scheduled-tasks/              # 排程工作
│   └── registry-safe-edit/           # 登錄檔安全編輯
│
├── engines/                          # Fork/Submodule（L0）
│   ├── uia-python/                   # Windows-Use Fork
│   ├── cua-loop/                     # cua_skill Fork
│   └── powerskills/                  # PowerSkills Submodule
│
├── lib/                              # 膠水層（L1）
│   ├── python/windows_agent/
│   └── powershell/
│
├── docs/
│   ├── architecture.md               # 本文件
│   ├── skill-md-schema.md
│   ├── skill-taxonomy.md
│   └── adr/
│
└── scripts/
    ├── install.ps1
    └── verify-environment.ps1
```

## 開發里程碑

| 階段 | 內容 | 狀態 |
|------|------|------|
| Phase 1 | 基礎結構、文件、Schema | ✅ 完成 |
| Phase 2 | PowerShell Track（PS Skills + Pester 測試） | 規劃中 |
| Phase 3 | COM Track（WinClaw 配方整合） | 規劃中 |
| Phase 4 | GUI Track（Fork + 動作 Schema 對齊） | 規劃中 |
| Phase 5 | WinRM + 統一稽核日誌 + Bootstrap | 規劃中 |
