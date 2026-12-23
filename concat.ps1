#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$OutputPath = 'repo-concat.txt',
    [string]$Root = (Get-Location).ProviderPath,
    [string[]]$Include = @(),
    [string[]]$Exclude = @(),
    [string[]]$ExcludeDirectories = @(),
    [string[]]$ExcludeDirectoryContaining = @()
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'library/internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

$rootPath = Get-Path $Root -Existing
$policyPath = Join-Path $PSScriptRoot 'library/templates/concat/default.json'
$policy = Read-Json $policyPath
$output = if (Test-RootedPath $OutputPath) { Get-Path $OutputPath } else { Resolve-PathFromBase $rootPath $OutputPath -PortableSeparators }
$treeExcludedDirectories = @($policy.excludedDirectories + $ExcludeDirectories | Where-Object { $_ } | Select-Object -Unique)
$treeExcludedContaining = @($policy.excludeDirectoryContaining + $ExcludeDirectoryContaining | Where-Object { $_ } | Select-Object -Unique)

$paths = @(
    Get-TreeFile -Root $rootPath `
        -ExcludeDirectories $treeExcludedDirectories `
        -ExcludeDirectoryContaining $treeExcludedContaining |
        & (Join-Path $PSScriptRoot 'library/concat/Query/Select-ConcatFile.ps1') `
            -Root $rootPath -Policy $policy -OutputPath $output `
            -Include $Include -Exclude $Exclude
)

$result = & (Join-Path $PSScriptRoot 'library/concat/Output/Write-ConcatFile.ps1') `
    -Root $rootPath -Paths $paths -OutputPath $output `
    -WhatIf:$WhatIfPreference `
    -Confirm:($ConfirmPreference -ne 'None' -and $ConfirmPreference -le [System.Management.Automation.ConfirmImpact]::Medium)

if ($null -ne $result) {
    "Wrote: $($result.Path)"
}
