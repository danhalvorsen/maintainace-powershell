@{
    RootModule = 'MaintenancePowerShell.psm1'
    ModuleVersion = '1.0.0'
    GUID = '5d5fd9bb-bd14-4faf-9b2b-f762fa2fc94b'
    PowerShellVersion = '7.5'
    AliasesToExport = @(
        'Invoke-MaintenanceComposition',
        'Setup-Library',
        'Test-Library',
        'concat'
    )
    FileList = @(
        'MaintenancePowerShell.psm1',
        'MaintenancePowerShell.psd1',
        'Composer.ps1',
        'Setup-Library.ps1',
        'Test-Library.ps1',
        'concat.ps1',
        'scripts/concat.ps1'
    )
}
