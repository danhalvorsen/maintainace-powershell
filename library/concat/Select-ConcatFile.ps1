#requires -Version 7.5
[CmdletBinding()]
[OutputType([string])]
param(
    [Parameter(Mandatory, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
    [string]$OutputPath,
    [string[]]$Include = @(),
    [string[]]$Exclude = @()
)
begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    $rootPath = Get-FragmentPath $Root -Existing
    $output = if ($OutputPath) { Get-FragmentPath $OutputPath }
    if ($Policy.schemaVersion -ne 1) { throw 'Unsupported concat policy version.' }
    foreach ($key in @('includedExtensions', 'includedFileNames', 'excludedFileNames', 'excludedPatterns')) {
        if ($Policy[$key] -isnot [array]) { throw "Invalid concat policy property: $key" }
    }
}
process {
    $full = Get-FragmentPath $Path -Existing
    $relative = Get-FragmentRelativePath -Root $rootPath -Path $full
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    $item = Get-Item -LiteralPath $full -Force
    $eligible = -not $item.PSIsContainer -and
        -not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -and
        -not [string]::Equals($full, $output, $comparison) -and
        ($item.Extension -in $Policy.includedExtensions -or $item.Name -in $Policy.includedFileNames) -and
        $item.Name -notin $Policy.excludedFileNames
    if ($eligible) {
        $denied = @(foreach ($pattern in $Policy.excludedPatterns) { if ($item.Name -like $pattern) { $pattern } })
        $omitted = @(foreach ($pattern in $Exclude) { if ($relative -like $pattern) { $pattern } })
        $included = @(foreach ($pattern in $Include) { if ($relative -like $pattern) { $pattern } })
        if ($denied.Count -eq 0 -and $omitted.Count -eq 0 -and ($Include.Count -eq 0 -or $included.Count -gt 0)) {
            $full
        }
    }
}
