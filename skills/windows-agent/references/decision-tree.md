# Windows Agent 決策樹

## 主要路由邏輯

```
使用者要求 Windows 自動化任務
│
├── 需要操作視覺 UI 元素（按鈕、選單、欄位）？
│   ├── 目標應用程式支援 COM Automation（Office 系列）？
│   │   └── YES → com-automation
│   └── 需要直接 UI 控制（非 Office 程式）？
│       └── YES → gui-automation
│
├── 系統層級操作？
│   ├── 登錄檔讀寫？ → registry-safe-edit
│   ├── 排程工作？   → scheduled-tasks
│   ├── 遠端主機？   → winrm-remoting
│   └── 其他 Shell / FS / 服務？ → powershell-patterns
│
└── 不確定？ → powershell-patterns（最通用）
```

## 可靠性排序（高→低）

1. **PowerShell API** — 最穩定，有型別，易測試
2. **COM Automation** — Office 原生介面，穩定但限 Office 環境
3. **GUI Automation (UIA)** — 適用任何視窗程式，但 UI 變動易碎

## 應用程式分類

| 應用程式 | 推薦方式 |
|---------|---------|
| Excel, Word, Outlook, PowerPoint | com-automation |
| 記事本、小畫家、計算機 | gui-automation |
| 瀏覽器 | gui-automation（或 playwright） |
| 系統設定、控制台 | powershell-patterns |
| 登錄檔 | registry-safe-edit |
| 遠端伺服器 | winrm-remoting |
| 排程器 | scheduled-tasks |

## 破壞性操作確認矩陣

| 操作類型 | 預設行為 | 需要確認 |
|---------|---------|---------|
| 讀取、列出、截圖 | 直接執行 | 否 |
| 建立檔案/資料夾 | 直接執行 | 否 |
| 修改檔案 | 先備份 | 提示 |
| 刪除檔案 | WhatIf 優先 | 是 |
| 停止/重啟服務 | WhatIf 優先 | 是 |
| 修改登錄檔 | 先匯出備份 | 是 |
| 重啟電腦 | 拒絕 | 需明確指令 |
