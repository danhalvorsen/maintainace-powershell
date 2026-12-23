#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Folder')]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Project,
    [Parameter(ParameterSetName = 'Folder')][string]$SolutionFolder,
    [Parameter(ParameterSetName = 'Root')][switch]$InRoot,
    [switch]$NoReferences
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../MaintenancePowerShell.DotNet.psd1') -Scope Local -Verbose:$false -ErrorAction Stop
}

process {
    MaintenancePowerShell.DotNet\Add-DotNetSolutionProject @PSBoundParameters -Verbose:($VerbosePreference -eq 'Continue') `
        -WhatIf:$WhatIfPreference -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
}
