#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [switch]$NoRestore
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../MaintenancePowerShell.DotNet.psd1') -Scope Local -Verbose:$false -ErrorAction Stop
}

process {
    MaintenancePowerShell.DotNet\Test-DotNetProject -Project $Project -NoRestore:$NoRestore -WhatIf:$WhatIfPreference `
        -Verbose:($VerbosePreference -eq 'Continue') -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
}
