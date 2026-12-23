#requires -Version 7.5
[CmdletBinding()]
[OutputType([string])]
param(
    [Parameter(Mandatory, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
    [string]$OutputPath,
    [Alias('FileExtensionFilter')]
    [string[]]$FileExtension = @(),
    [string[]]$Include = @(),
    [string[]]$Exclude = @()
)
begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    $rootPath = Get-Path $Root -Existing
    $output = if ($OutputPath) { Get-Path $OutputPath }
    if ($Policy.schemaVersion -ne 1) { throw 'Unsupported concat policy version.' }
    foreach ($key in @('includedExtensions', 'includedFileNames', 'excludedFileNames', 'excludedPatterns')) {
        if ($Policy[$key] -isnot [array]) { throw "Invalid concat policy property: $key" }
    }
    $extensions = @(
        foreach ($extension in $FileExtension) {
            if (-not [string]::IsNullOrWhiteSpace($extension)) {
                if ($extension.StartsWith('.')) { $extension.ToLowerInvariant() } else { ".$($extension.ToLowerInvariant())" }
            }
        }
    ) | Select-Object -Unique
    $extensionRegex = $null
    if ($extensions.Count -gt 0) {
        $parts = @(
            foreach ($extension in $extensions) {
                Escape-RegexLiteral ($extension.TrimStart('.'))
            }
        )
        $pattern = '^\.(?:' + ($parts -join '|') + ')$'
        $extensionRegex = Resolve-RegexPattern -Pattern $pattern
    }
}
process {
    $full = Get-Path $Path -Existing
    $relative = Get-RelativePath -Root $rootPath -Path $full
    $comparison = Get-PathComparison
    $item = Get-FileMetadata $full
    $matchesExtensionFilter = if ($null -eq $extensionRegex) {
        $true
    } else {
        Test-RegexPatternMatch -Text $item.Extension -Regex $extensionRegex
    }
    $eligible = -not $item.IsLink -and
        -not [string]::Equals($full, $output, $comparison) -and
        ($item.Extension -in $Policy.includedExtensions -or $item.Name -in $Policy.includedFileNames) -and
        $matchesExtensionFilter -and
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
