#Requires -Version 7.0
<#
.SYNOPSIS
    驗證 Windows Agent Suite 執行環境
#>

$ErrorActionPreference = 'Continue'
$allPassed = $true

function Test-Requirement {
    param([string]$Name, [scriptblock]$Test, [string]$Fix)
    try {
        $result = & $Test
        if ($result) {
            Write-Host "  ✓ $Name" -ForegroundColor Green
        }
        else {
            Write-Host "  ✗ $Name — $Fix" -ForegroundColor Red
            $script:allPassed = $false
        }
    }
    catch {
        Write-Host "  ✗ $Name — $Fix" -ForegroundColor Red
        $script:allPassed = $false
    }
}

Write-Host "`n環境驗證中..." -ForegroundColor Cyan

# PowerShell 版本
Test-Requirement "PowerShell 7+" {
    $PSVersionTable.PSVersion.Major -ge 7
} "安裝 PowerShell 7+：winget install Microsoft.PowerShell"

# Python
Test-Requirement "Python 3.11+" {
    $v = python --version 2>&1
    if ($v -match "Python (\d+)\.(\d+)") {
        [int]$matches[1] -ge 3 -and [int]$matches[2] -ge 11
    }
} "安裝 Python 3.11+：winget install Python.Python.3.11"

# Git
Test-Requirement "Git" {
    git --version | Out-Null
    $true
} "安裝 Git：winget install Git.Git"

# Windows 版本
Test-Requirement "Windows 10/11" {
    $os = [System.Environment]::OSVersion.Version
    $os.Major -ge 10
} "需要 Windows 10 或更新版本"

# 稽核目錄
Test-Requirement "稽核目錄" {
    Test-Path (Join-Path $env:LOCALAPPDATA "windows-agent")
} "執行 install.ps1 建立目錄"

Write-Host ""
if ($allPassed) {
    Write-Host "所有環境需求已滿足 ✓" -ForegroundColor Green
}
else {
    Write-Host "部分需求未滿足，請依上方提示安裝缺少的元件" -ForegroundColor Yellow
}
