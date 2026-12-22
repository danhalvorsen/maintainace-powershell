function Find-RelocatedProject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$MissingPath,
        [Parameter(Mandatory)][string[]]$SearchFolder
    )
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $visited = [Collections.Generic.HashSet[string]]::new($comparer)
    $pending = [Collections.Generic.Stack[string]]::new()
    $name = Get-PathPart $MissingPath
    foreach ($folder in $SearchFolder) { $pending.Push((Get-Path $folder -Existing)) }
    $matches = @(while ($pending.Count) {
        $directory = $pending.Pop()
        if (-not $visited.Add([IO.Path]::TrimEndingDirectorySeparator($directory))) { continue }
        foreach ($item in Get-ChildItem -LiteralPath $directory -Force -ErrorAction Stop) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            if ($item.PSIsContainer) {
                if ($item.Name -notin @('.git', '.vs', 'bin', 'obj', 'artifacts', 'node_modules')) {
                    $pending.Push($item.FullName)
                }
            } elseif ($comparer.Equals($item.Name, $name)) {
                Get-Project $item.FullName
            }
        }
    })
    if ($matches.Count -gt 1) { throw "Ambiguous relocation for '$MissingPath': $($matches -join ', ')" }
    $matches
}
