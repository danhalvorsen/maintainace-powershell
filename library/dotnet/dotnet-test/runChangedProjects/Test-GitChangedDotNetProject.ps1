#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Working')]
param(
    [string]$RepositoryPath = '.',
    [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
    [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
    [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly,
    [switch]$NoRestore,
    [switch]$DependentTests,
    [ValidateSet('quiet', 'minimal', 'normal', 'detailed', 'diagnostic')][string]$Verbosity
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../MaintenancePowerShell.DotNet.psd1') -Scope Local -Verbose:$false -ErrorAction Stop
MaintenancePowerShell.DotNet\Test-GitChangedDotNetProject @PSBoundParameters -WhatIf:$WhatIfPreference `
    -Verbose:($VerbosePreference -eq 'Continue') -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
