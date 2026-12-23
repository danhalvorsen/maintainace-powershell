#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Project
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../MaintenancePowerShell.DotNet.psd1' -Scope Local) -Verbose:$false -ErrorAction Stop
}

process {
    MaintenancePowerShell.DotNet\Remove-DotNetSolutionProject @PSBoundParameters -Verbose:($VerbosePreference -eq 'Continue') `
        -WhatIf:$WhatIfPreference -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
}
