#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$OutputPath = 'repo-concat.txt',
    [string]$Root = (Get-Location).ProviderPath,
    [string[]]$Include = @(),
    [string[]]$Exclude = @()
)
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot '../concat.ps1') @PSBoundParameters
