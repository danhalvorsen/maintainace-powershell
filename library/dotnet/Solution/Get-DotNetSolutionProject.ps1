#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [string]$Query = '*'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../MaintenancePowerShell.DotNet.psd1' -Scope Local) -Verbose:$false -ErrorAction Stop
}

process {
    MaintenancePowerShell.DotNet\Get-DotNetSolutionProject @PSBoundParameters -Verbose:($VerbosePreference -eq 'Continue')
}
