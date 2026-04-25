# 安全操作清單

## 執行前必確認

### 系統層級操作
- [ ] 確認目標路徑在使用者設定檔內，或已獲明確授權
- [ ] 破壞性操作先加 `-WhatIf` / `--dry-run` 預覽
- [ ] 重要資料已備份（登錄檔匯出、檔案複製）

### PowerShell 執行
- [ ] 使用 `-ErrorAction Stop` 確保錯誤被捕捉
- [ ] 使用 `try/catch` 處理例外
- [ ] 避免 `Invoke-Expression`（命令注入風險）
- [ ] 路徑使用引號包裹（含空格）

### COM Automation
- [ ] Office 應用程式操作後呼叫 `Marshal.ReleaseComObject`
- [ ] 使用 `try/finally` 確保 COM 物件釋放
- [ ] 大量操作前關閉螢幕更新（`Application.ScreenUpdating = $false`）

### GUI Automation
- [ ] 操作前截圖記錄初始狀態
- [ ] 等待元素出現後再操作（避免時序問題）
- [ ] 操作後驗證狀態變更

### 登錄檔操作
- [ ] 操作前匯出目標機碼：`reg export HKEY... backup.reg`
- [ ] 僅操作已知安全的機碼
- [ ] 記錄每個變更供回滾使用

## 禁止操作清單

永遠不執行以下操作，除非使用者明確書面確認：

- `Remove-Item -Recurse C:\Windows\*`（系統目錄刪除）
- `reg delete HKLM\SYSTEM\*`（系統登錄機碼）
- `Stop-Service wuauserv`（Windows Update）
- `Restart-Computer`（重啟）
- `Format-Volume`（格式化）
- 任何 `--force` + 系統路徑的組合

## 稽核記錄格式

每次操作記錄至 `%LOCALAPPDATA%\windows-agent\audit.jsonl`：

```json
{
  "timestamp": "2026-04-25T10:30:00Z",
  "skill": "powershell-patterns",
  "verb": "Remove-Item",
  "target": "C:\\Users\\eda\\temp\\old.txt",
  "dry_run": false,
  "result": "success",
  "caller": "windows-agent"
}
```
