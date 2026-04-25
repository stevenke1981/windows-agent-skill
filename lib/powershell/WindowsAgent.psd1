@{
    ModuleVersion     = '1.0.0'
    RootModule        = 'WindowsAgent.psm1'
    Author            = 'stevenke1981'
    Description       = 'Windows Agent Suite PowerShell 膠水模組'
    PowerShellVersion = '7.0'
    FunctionsToExport = @(
        'Write-AgentAudit',
        'Get-RegistryValueSafe',
        'Set-RegistryValueSafe'
    )
    PrivateData       = @{
        PSData = @{
            Tags       = @('Windows', 'Automation', 'Agent', 'Claude')
            ProjectUri = 'https://github.com/stevenke1981/windows-agent-skill'
        }
    }
}
