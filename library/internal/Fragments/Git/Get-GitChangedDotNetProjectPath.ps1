function Get-GitChangedDotNetProjectPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$RepositoryPath, [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Changes)

    $sources = [Collections.Generic.List[object]]::new()
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $seen = [Collections.Generic.HashSet[string]]::new($comparer)
    foreach ($change in $Changes) {
        if (Test-DotNetProjectFileName $change.Path -IncludeGeneric) {
            $file = (Resolve-ContainedPath $RepositoryPath $change.Path).FullPath
            if ($seen.Add($file)) { $file }
        } else { $sources.Add($change) }
    }
    $sources | Resolve-GitProject -RepositoryPath $RepositoryPath -Type DotNet | ForEach-Object {
        $file = Join-Path $RepositoryPath $_.ProjectFile
        if ($seen.Add($file)) { $file }
    }
}
