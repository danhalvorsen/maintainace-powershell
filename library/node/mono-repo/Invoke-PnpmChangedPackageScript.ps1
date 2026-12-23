#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Working')]
param(
    [Parameter(Mandatory, Position = 0)][string]$Root,
    [Parameter(Mandatory)][ValidateSet('build','test')][string]$Script,
    [Parameter(Mandatory, ParameterSetName = 'Branch')][ValidateNotNullOrWhiteSpace()][string]$BaseBranch,
    [Parameter(ParameterSetName = 'Staged')][switch]$StagedOnly,
    [Parameter(ParameterSetName = 'Unstaged')][switch]$UnstagedOnly
)

$ErrorActionPreference = 'Stop'
$Script = $Script.ToLowerInvariant()
Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
$query = @{ Root = $Root }
foreach ($key in 'BaseBranch','StagedOnly','UnstagedOnly') {
    if ($PSBoundParameters.ContainsKey($key)) { $query[$key] = $PSBoundParameters[$key] }
}
$runnable = @(foreach ($package in Get-GitChangedPnpmPackage @query) {
    $manifest = Read-Json $package.ManifestPath
    if ($manifest.Contains('scripts') -and $manifest.scripts -isnot [Collections.IDictionary]) {
        throw "Expected a scripts object in '$($package.ManifestPath)'."
    }
    if (-not $manifest.scripts -or -not $manifest.scripts.Contains($Script)) {
        Write-Warning "Skipping '$($package.Path)': no '$Script' script."
        continue
    }
    Assert-NpmPackageName $package.Name
    $package
})
if (-not $runnable.Count) { return }
if ($PSCmdlet.ShouldProcess(($runnable.Name -join ', '), "Run pnpm $Script")) {
    $arguments = @(
        '--dir', (Get-Path $Root -Existing), '--config.verify-deps-before-run=false'
        foreach ($package in $runnable) { '--filter'; $package.Name }
        '--recursive', 'run', $Script
    )
    Invoke-NativeCommand -Command pnpm -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
    $runnable
}
