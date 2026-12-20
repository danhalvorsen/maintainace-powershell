#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)][string]$Name,
    [string]$Root = (Get-Location).ProviderPath
)

$ErrorActionPreference = 'Stop'

if ($PSCmdlet.ShouldProcess($Root, "Initialize npm module $Name")) {
    & (Join-Path $PSScriptRoot 'New-NpmModule.ps1') -Root $Root -Name $Name -Verbose:($VerbosePreference -eq 'Continue')
}
