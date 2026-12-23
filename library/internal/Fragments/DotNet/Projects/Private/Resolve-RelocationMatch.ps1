function Resolve-RelocationMatch {
    param([string]$MissingPath, [Collections.IDictionary]$Index)

    $paths = $Index[(Get-PathPart $MissingPath)]
    if ($null -eq $paths) { return }
    if ($paths.Count -gt 1) { throw "Ambiguous relocation for '$MissingPath': $($paths -join ', ')" }
    $paths
}
