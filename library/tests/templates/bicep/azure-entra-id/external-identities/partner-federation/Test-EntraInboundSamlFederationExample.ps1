#requires -Version 7.5
[CmdletBinding()]
[OutputType([bool])]
param()

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../../../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
$example = Join-Path $PSScriptRoot '../../../../../../templates/bicep/azure-entra-id/external-identities/partner-federation/example.bicepparam'
$path = Get-Path -Path $example -Existing
Invoke-NativeCommand -Command bicep -Arguments @('snapshot', $path, '--mode', 'validate') |
    ForEach-Object { Write-Verbose $_ }
$true
