#Requires -Version 7.0
<#
.SYNOPSIS
    Windows Agent Suite 環境初始化腳本
.DESCRIPTION
    安裝 Python 虛擬環境、PowerShell 模組，並初始化 git submodules
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$SkipPython,
    [switch]$SkipSubmodules
)

$ErrorActionPreference = 'Stop'
$ProjectRoot = $PSScriptRoot | Split-Path -Parent

Write-Host "=== Windows Agent Suite 初始化 ===" -ForegroundColor Cyan

# 1. 初始化 git submodules
if (-not $SkipSubmodules) {
    Write-Host "`n[1/4] 初始化 git submodules..." -ForegroundColor Yellow
    if ($PSCmdlet.ShouldProcess("git submodules", "Initialize")) {
        Push-Location $ProjectRoot
        try {
            git submodule update --init --recursive
            Write-Host "  ✓ Submodules 初始化完成" -ForegroundColor Green
        }
        catch {
            Write-Warning "Submodules 初始化失敗（可能尚未設定）：$($_.Exception.Message)"
        }
        finally {
            Pop-Location
        }
    }
}

# 2. Python 虛擬環境
if (-not $SkipPython) {
    Write-Host "`n[2/4] 設定 Python 環境..." -ForegroundColor Yellow
    $venvPath = Join-Path $ProjectRoot ".venv"

    if (-not (Test-Path $venvPath)) {
        if ($PSCmdlet.ShouldProcess($venvPath, "Create Python venv")) {
            python -m venv $venvPath
            Write-Host "  ✓ 虛擬環境建立於 $venvPath" -ForegroundColor Green
        }
    }
    else {
        Write-Host "  ✓ 虛擬環境已存在" -ForegroundColor Green
    }

    # 安裝依賴
    $pipPath = Join-Path $venvPath "Scripts\pip.exe"
    $requirementsPath = Join-Path $ProjectRoot "lib\python\requirements.txt"

    if ((Test-Path $pipPath) -and (Test-Path $requirementsPath)) {
        if ($PSCmdlet.ShouldProcess("pip install", "Install requirements")) {
            & $pipPath install -r $requirementsPath --quiet
            Write-Host "  ✓ Python 套件安裝完成" -ForegroundColor Green
        }
    }
}

# 3. 建立稽核日誌目錄
Write-Host "`n[3/4] 建立稽核日誌目錄..." -ForegroundColor Yellow
$auditDir = Join-Path $env:LOCALAPPDATA "windows-agent"
if (-not (Test-Path $auditDir)) {
    New-Item -ItemType Directory -Path $auditDir -Force | Out-Null
}
Write-Host "  ✓ 稽核目錄：$auditDir" -ForegroundColor Green

# 4. 驗證環境
Write-Host "`n[4/4] 驗證環境..." -ForegroundColor Yellow
& (Join-Path $PSScriptRoot "verify-environment.ps1")

Write-Host "`n=== 初始化完成 ===" -ForegroundColor Cyan
Write-Host "在 Claude Code 中執行：/skill windows-agent 開始使用`n"
