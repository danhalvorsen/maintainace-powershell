function Resolve-DotNetSolutionMember {
    param([string]$Solution, $Entry, [string[]]$Roots, [StringComparison]$Comparison, [Lazy[object]]$Index)

    $old = Resolve-DotNetEntryPath $Solution $Entry.Value
    $parent = Get-DirectoryPrefix (Get-PathPart $old -Part Parent)
    $selected = $false
    foreach ($prefix in $Roots) {
        if ($old.StartsWith($prefix,$Comparison) -or $prefix.StartsWith($parent,$Comparison)) { $selected = $true; break }
    }
    $target = $old
    if (-not (Test-FileSystemPath $old -Kind File)) {
        $target = Resolve-RelocationMatch $old $Index.get_Value()
        if (-not $target) {
            if (-not $selected) { return }
            throw "No relocated project found for '$old' referenced by '$Solution' under: $($Roots -join ', ')"
        }
        $selected = $true
    }
    [pscustomobject]@{ OldPath = $old; Path = $target; Selected = $selected; Entry = $Entry }
}
