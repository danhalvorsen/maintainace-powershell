#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../MaintenancePowerShell.DotNet.psd1' -Scope Local) -Verbose:$false -ErrorAction Stop
}

process {
    MaintenancePowerShell.DotNet\Get-DotNetProjectReference @PSBoundParameters -Verbose:($VerbosePreference -eq 'Continue')
}
