#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$OutputPath = 'repo-concat.txt',
    [string]$Root = (Get-Location).ProviderPath,
    [string[]]$Include = @(),
    [string[]]$Exclude = @()
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'library/internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
$rootPath = Get-FragmentPath $Root -Existing
$output = if ([IO.Path]::IsPathRooted($OutputPath)) { $OutputPath } else { Join-Path $rootPath $OutputPath }
$policy = Read-FragmentJson (Join-Path $PSScriptRoot 'library/templates/concat/default.json')
$files = @(
    & (Join-Path $PSScriptRoot 'library/folders/actions/Get-TreeFile.ps1') -Root $rootPath -ExcludeDirectories $policy.excludedDirectories -ExcludeDirectoryContaining $policy.excludeDirectoryContaining |
        & (Join-Path $PSScriptRoot 'library/concat/Select-ConcatFile.ps1') -Root $rootPath -Policy $policy -OutputPath $output -Include $Include -Exclude $Exclude
)
$parameters = @{ Root = $rootPath; Paths = $files; OutputPath = $output; WhatIf = $WhatIfPreference }
if ($PSBoundParameters.ContainsKey('Confirm')) { $parameters.Confirm = $PSBoundParameters.Confirm }
$result = & (Join-Path $PSScriptRoot 'library/concat/Write-ConcatFile.ps1') @parameters
if ($null -ne $result) { "Wrote $($result.Count) files to $($result.Path)" }
