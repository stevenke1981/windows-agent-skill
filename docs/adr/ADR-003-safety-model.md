# ADR-003：破壞性動詞預設乾跑

**狀態：** 已接受

## 決定

Remove、Stop、Restart、Format、Delete 等破壞性動詞，Python 層預設 `dry_run=True`，PowerShell 層預設 `-WhatIf`。

## 理由

- Agent 驅動執行時安全第一
- 符合 Claude Code 的權限確認模型
- 稽核日誌記錄所有動作（包含 dry_run）

## 取捨

- 互動式用戶需額外 `-Confirm` 或設定 `dry_run=False`
- 提升初次使用信心

## 替代方案（已否決）

**僅允許清單：** PS 動詞組合太多，維護困難，易有遺漏。
