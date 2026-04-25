#Requires -Version 7.0
<#
.SYNOPSIS
    Windows Agent Suite — PowerShell 膠水模組
.DESCRIPTION
    統一 PowerShell 介面，整合 PowerSkills 和各子 Skill 的操作。
#>

$script:AuditLog = Join-Path $env:LOCALAPPDATA "windows-agent\audit.jsonl"

#region 稽核記錄

function Write-AgentAudit {
    [CmdletBinding()]
    param(
        [string]$Skill,
        [string]$ActionType,
        [string]$Target,
        [bool]$DryRun,
        [ValidateSet('success','failure','skipped','pending')]
        [string]$Result,
        [string]$Error
    )

    $entry = [ordered]@{
        timestamp   = (Get-Date -Format "o")
        skill       = $Skill
        action_type = $ActionType
        target      = $Target
        dry_run     = $DryRun
        result      = $Result
    }
    if ($Error) { $entry.error = $Error }

    $logDir = Split-Path $script:AuditLog -Parent
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }

    $entry | ConvertTo-Json -Compress | Add-Content -Path $script:AuditLog -Encoding UTF8
}

#endregion

#region 登錄檔安全操作

function Get-RegistryValueSafe {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Key,
        [Parameter(Mandatory)][string]$Name
    )

    try {
        $value = Get-ItemPropertyValue -Path $Key -Name $Name -ErrorAction Stop
        Write-AgentAudit -Skill "registry-safe-edit" -ActionType "read" -Target "$Key\$Name" -DryRun $false -Result "success"
        return $value
    }
    catch [System.Management.Automation.ItemNotFoundException] {
        Write-Warning "機碼不存在：$Key"
        Write-AgentAudit -Skill "registry-safe-edit" -ActionType "read" -Target "$Key\$Name" -DryRun $false -Result "failure" -Error "NotFound"
        return $null
    }
}

function Set-RegistryValueSafe {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$Key,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)]$Value,
        [Microsoft.Win32.RegistryValueKind]$Type = [Microsoft.Win32.RegistryValueKind]::String
    )

    # 自動備份
    $backupDir = Join-Path $env:LOCALAPPDATA "windows-agent\registry-backups"
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupFile = Join-Path $backupDir "backup_$timestamp.reg"
    $regPath = $Key -replace '^HKCU:', 'HKEY_CURRENT_USER' -replace '^HKLM:', 'HKEY_LOCAL_MACHINE'
    reg export $regPath $backupFile /y 2>$null | Out-Null
    Write-Verbose "備份至：$backupFile"

    if ($PSCmdlet.ShouldProcess("$Key\$Name", "Set to '$Value'")) {
        try {
            if (-not (Test-Path $Key)) { New-Item -Path $Key -Force | Out-Null }
            Set-ItemProperty -Path $Key -Name $Name -Value $Value -Type $Type -ErrorAction Stop
            Write-AgentAudit -Skill "registry-safe-edit" -ActionType "modify" -Target "$Key\$Name" -DryRun $false -Result "success"
        }
        catch {
            Write-AgentAudit -Skill "registry-safe-edit" -ActionType "modify" -Target "$Key\$Name" -DryRun $false -Result "failure" -Error $_.Exception.Message
            throw
        }
    }
    else {
        Write-AgentAudit -Skill "registry-safe-edit" -ActionType "modify" -Target "$Key\$Name" -DryRun $true -Result "skipped"
    }
}

#endregion

#region 匯出

Export-ModuleMember -Function @(
    'Write-AgentAudit',
    'Get-RegistryValueSafe',
    'Set-RegistryValueSafe'
)
