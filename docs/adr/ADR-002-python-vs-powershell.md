# ADR-002：雙執行時（Python + PowerShell）

**狀態：** 已接受

## 決定

GUI/Vision 任務使用 Python；系統/COM 任務使用 PowerShell。不強制統一。

## 理由

- **Python：** 視覺推理（截圖 OCR）、UIA 樹操作、LLM 整合
- **PowerShell：** 系統 API、DSC、WinRM 遠端、COM Automation、模組生態系成熟

## 取捨

- 需要安裝並維護兩套執行環境
- `install.ps1` 統一管理兩者的安裝

## 替代方案（已否決）

**Python only (pywin32)：** 失去 PS 原生 DSC/模組/遠端生態系，COM 操作不夠慣用。
