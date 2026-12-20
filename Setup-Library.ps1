#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
$dependency = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'library/tests/dependencies.psd1')
$arguments = @{
    Name = $dependency.Name
    Version = [version]$dependency.Version
    Repository = $dependency.Repository
    Scope = 'CurrentUser'
    WhatIf = $WhatIfPreference
    Verbose = ($VerbosePreference -eq 'Continue')
}
if ($PSBoundParameters.ContainsKey('Confirm')) { $arguments.Confirm = $PSBoundParameters.Confirm }
& (Join-Path $PSScriptRoot 'library/powershell/Modules/Install-PowerShellModule.ps1') @arguments
