# Windows Agent Skill Suite

統一的 Windows 自動化 Agent Skill 整合專案，整合 7 個頂尖開源資源，為 Claude Code 提供完整的 Windows 操作能力。

## 整合來源

| 專案 | 貢獻 | 整合方式 |
|------|------|----------|
| [Windows-Use](https://github.com/CursorTouch/Windows-Use) | Windows UI Automation API、GUI 控制 | Fork → `engines/uia-python/` |
| [WinClaw](https://github.com/itc-ou-shigou/winclaw) | PowerShell + COM Automation 配方 | 萃取模式 → `skills/com-automation/` |
| [microsoft/skills](https://github.com/microsoft/skills) | 官方 SKILL.md Schema、Azure 整合 | 引用 Schema → `docs/skill-md-schema.md` |
| [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills) | 1000+ Skill 分類法 | 萃取分類 → `docs/skill-taxonomy.md` |
| [PowerShell Windows Patterns](https://github.com/athility/krashitos-ai-os-portfolio) | PS 錯誤處理、最佳實務模式 | 合併 → `skills/powershell-patterns/` |
| [PowerSkills](https://github.com/aloth/PowerSkills) | PowerShell 自動化工具包 | Submodule → `engines/powerskills/` |
| [microsoft/cua_skill](https://github.com/microsoft/cua_skill) | GUI 自主代理框架 | Fork → `engines/cua-loop/` |

## 架構層次

```
L3 Master  skills/windows-agent/     ← Claude 的入口點
L2 Skills  skills/*/                 ← 各領域 SKILL.md
L1 Glue    lib/                      ← 統一 API 適配層
L0 Engines engines/                  ← 原始 Fork/Submodule
```

## 快速開始

```powershell
# 1. 初始化環境
.\scripts\install.ps1

# 2. 驗證環境
.\scripts\verify-environment.ps1

# 3. Claude Code 載入 Master Skill
# 在 Claude Code 中：/skill windows-agent
```

## 可用 Skills

- **windows-agent** — 主路由器，自動選擇正確的子 Skill
- **gui-automation** — 螢幕截圖 + UIA 元素 + 點擊/輸入迴圈
- **powershell-patterns** — 慣用 PS 錯誤處理與最佳實務
- **com-automation** — Word / Excel / Outlook / Shell.Application
- **winrm-remoting** — 遠端 PowerShell 工作階段
- **scheduled-tasks** — 排程工作管理
- **registry-safe-edit** — 可回滾的登錄檔編輯

## 安全模型

- 破壞性動詞（Remove、Stop、Restart）預設乾跑（dry-run）
- 每次操作記錄至 `%LOCALAPPDATA%\windows-agent\audit.jsonl`
- 使用者設定檔目錄外的操作需確認

## 環境需求

- Windows 10/11
- PowerShell 7+
- Python 3.11+

## 授權

MIT License — 各整合來源保有原始授權，詳見 `docs/architecture.md`。
