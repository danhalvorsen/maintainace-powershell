#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [switch]$Clean
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot 'Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
}

process {
    $action = if ($Clean) { 'ci' } else { 'install' }
    Invoke-NpmCommand -Path $Path -Arguments $action -Verbose:($VerbosePreference -eq 'Continue') `
        -WhatIf:$WhatIfPreference -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)
}
