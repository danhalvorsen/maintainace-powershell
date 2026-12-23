#requires -Version 7.5
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Commands/Build-GitChangedSolutionProject.ps1')
. (Join-Path $PSScriptRoot 'Commands/Test-DotNetProject.ps1')
. (Join-Path $PSScriptRoot 'Commands/Test-GitChangedDotNetProject.ps1')
Export-ModuleMember -Function (Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'MaintenancePowerShell.DotNet.psd1')).FunctionsToExport
