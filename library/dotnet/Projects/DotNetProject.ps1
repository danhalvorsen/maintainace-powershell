#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)][string]$Type,
    [Parameter(Mandatory, Position = 1)][string]$Name,
    [string]$Framework = 'net10.0'
)

$ErrorActionPreference = 'Stop'

if ($PSCmdlet.ShouldProcess($Name, "Create $Type project")) {
    & (Join-Path $PSScriptRoot 'New-DotNetProject.ps1') -Path $Name -Name $Name -Type $Type -Framework $Framework -Verbose:($VerbosePreference -eq 'Continue')
}
