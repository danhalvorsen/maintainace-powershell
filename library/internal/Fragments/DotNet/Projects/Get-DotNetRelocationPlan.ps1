function Get-DotNetRelocationPlan {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Solution, [Parameter(Mandatory)][string[]]$SearchFolder)

    $solutionPath = Get-Solution $Solution
    $root = [IO.Path]::GetDirectoryName($solutionPath)
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    $roots = @(foreach ($folder in $SearchFolder) {
        (Get-Path $folder -Existing).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    })
    $members = [Collections.Generic.Dictionary[string,string]]::new($comparer)
    $destinations = [Collections.Generic.HashSet[string]]::new($comparer)
    $files = [Collections.Generic.Queue[object]]::new()
    $files.Enqueue(@{ Path = $solutionPath; OldPath = $solutionPath; Selected = $true })
    while ($files.Count) {
        $file = $files.Dequeue()
        $isSolution = $file.Path -eq $solutionPath
        $directory = [IO.Path]::GetDirectoryName($file.Path)
        $reader = [IO.StreamReader]::new($file.Path, [Text.UTF8Encoding]::new($false,$true), $true)
        try { $text = $reader.ReadToEnd(); $encoding = $reader.CurrentEncoding } finally { $reader.Dispose() }
        $edits = @(foreach ($entry in Get-DotNetPathEntry -Path $file.Path -Text $text) {
            $literal = $entry.Value.Replace('\', [IO.Path]::DirectorySeparatorChar)
            $current = [IO.Path]::GetFullPath($literal, $directory)
            $old = [IO.Path]::GetFullPath($literal, [IO.Path]::GetDirectoryName($file.OldPath))
            $selected = $false
            if ($isSolution) {
                foreach ($prefix in $roots) {
                    if ($current.StartsWith($prefix,$comparison) -or $prefix.StartsWith(([IO.Path]::GetDirectoryName($current) + [IO.Path]::DirectorySeparatorChar),$comparison)) { $selected = $true; break }
                }
            }
            $target = $current
            if (-not $isSolution -and $members.ContainsKey($old)) {
                $target = $members[$old]
            } elseif (-not [IO.File]::Exists($current)) {
                if (-not $isSolution -and -not $file.Selected) { continue }
                if (-not $isSolution -and [IO.File]::Exists($old)) { $target = $old }
                else {
                    $target = Find-RelocatedProject -MissingPath $current -SearchFolder $roots
                    if (-not $target) {
                        if ($isSolution -and -not $selected) { continue }
                        throw "No relocated project found for '$current' referenced by '$($file.Path)' under: $($roots -join ', ')"
                    }
                }
            }
            if ($isSolution) {
                if (-not $destinations.Add($target)) { throw "Multiple solution entries resolve to '$target'." }
                $members.Add($current, $target)
                if ($target.StartsWith(($root.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar),$comparison)) {
                    $files.Enqueue(@{ Path = $target; OldPath = $current; Selected = $selected -or -not $comparer.Equals($current,$target) })
                }
            }
            if ($comparer.Equals($current,$target)) { continue }
            $relative = [IO.Path]::GetRelativePath($directory,$target)
            if ($entry.Value.Contains('\') -or ($isSolution -and $file.Path.EndsWith('.sln',$comparison))) { $relative = $relative.Replace('/','\') }
            else { $relative = $relative.Replace('\','/') }
            $replacement = if ($entry.Quote) { [Security.SecurityElement]::Escape($relative) } else { $relative }
            [pscustomobject]@{ Entry = $entry; Replacement = $replacement; Description = "$($file.Path): $($entry.Value) -> $relative" }
        })
        if ($edits.Count) {
            $updated = $text
            foreach ($edit in ($edits | Sort-Object { $_.Entry.Start } -Descending)) {
                $updated = $updated.Remove($edit.Entry.Start,$edit.Entry.Length).Insert($edit.Entry.Start,$edit.Replacement)
            }
            [pscustomobject]@{ Path = $file.Path; Original = $text; Updated = $updated; Encoding = $encoding; Changes = $edits.Description }
        }
    }
}
