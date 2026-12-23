@{
    RootModule = 'MaintenancePowerShell.DotNet.psm1'
    ModuleVersion = '0.1.0'
    GUID = '85e53e84-c637-4241-b9fc-342389865c40'
    PowerShellVersion = '7.5'
    NestedModules = @('../internal/Fragment.psm1')
    FunctionsToExport = @(
        'Build-GitChangedSolutionProject', 'Get-DotNetProjectInfo', 'Test-DotNetProject', 'Test-GitChangedDotNetProject',
        'Add-DotNetSolutionProject', 'Get-DotNetSolutionProject', 'Set-DotNetSolutionProject', 'Remove-DotNetSolutionProject',
        'Add-DotNetProjectReference', 'Get-DotNetProjectReference', 'Set-DotNetProjectReference', 'Remove-DotNetProjectReference'
    )
    CmdletsToExport = @()
    VariablesToExport = @()
    AliasesToExport = @()
}
