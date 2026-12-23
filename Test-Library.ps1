#requires -Version 7.5
[CmdletBinding()]
param([switch]$IncludeDotNet)

$ErrorActionPreference = 'Stop'
$libraryRoot = Join-Path $PSScriptRoot 'library'
$testRoot = Join-Path $libraryRoot 'tests'
if (-not (Test-Path -LiteralPath $testRoot -PathType Container)) {
    throw "Test directory not found: $testRoot"
}

# Parse only repository-owned source, not installed dependencies.
$sourceDirectories = @($libraryRoot, (Join-Path $PSScriptRoot 'certificates'), (Join-Path $PSScriptRoot 'scripts'))
$files = @(
    Get-ChildItem -LiteralPath $PSScriptRoot -File
    foreach ($directory in $sourceDirectories) {
        if (Test-Path -LiteralPath $directory -PathType Container) {
            Get-ChildItem -LiteralPath $directory -Recurse -File
        }
    }
) | Where-Object { $_.Extension -in @('.ps1', '.psm1', '.psd1') } |
    Sort-Object FullName -CaseSensitive

foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) {
        throw "PowerShell parse error: $($file.FullName)`n$($errors -join "`n")"
    }
}

$dependency = Import-PowerShellDataFile -LiteralPath (Join-Path $testRoot 'dependencies.psd1')
$testModule = Join-Path $libraryRoot 'powershell/Modules/Test-PowerShellModule.ps1'
$cache = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) $dependency.LocalModuleCache
$manifest = Join-Path $cache $dependency.Name $dependency.Version "$($dependency.Name).psd1"
$moduleName = $dependency.Name
if (Test-Path -LiteralPath $manifest -PathType Leaf) {
    $moduleName = $manifest
} elseif (-not (& $testModule -Name $dependency.Name -RequiredVersion $dependency.Version)) {
    throw "Required module $($dependency.Name) $($dependency.Version) is missing. Run pnpm run setup."
}
Import-Module -Name $moduleName -RequiredVersion $dependency.Version -Verbose:$false -ErrorAction Stop
$configuration = New-PesterConfiguration
$configuration.Run.Path = $testRoot
$configuration.Run.PassThru = $true
$configuration.Output.Verbosity = 'Detailed'
if (-not $IncludeDotNet) { $configuration.Filter.ExcludeTag = @('DotNetIntegration') }
$result = Invoke-Pester -Configuration $configuration

if ($null -eq $result -or $result.TotalCount -eq 0) {
    throw 'Pester did not discover any tests. Check the test path and filters.'
}
if ($result.Result -ne 'Passed') { throw "Pester failed: $($result.FailedCount) failures." }
if ($result.PassedCount -eq 0) { throw 'Pester completed without a passing test.' }
