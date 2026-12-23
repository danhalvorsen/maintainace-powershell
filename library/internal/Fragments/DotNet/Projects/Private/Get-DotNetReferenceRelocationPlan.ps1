function Get-DotNetReferenceRelocationPlan {
    param($Member, [Collections.Generic.Dictionary[string,string]]$Members, [string[]]$Roots, [Lazy[object]]$Index)

    $doc = Read-DotNetPathDocument $Member.Path
    $edits = @(foreach ($entry in Get-DotNetPathEntry $Member.Path $doc.Original) {
        $current = Resolve-DotNetEntryPath $Member.Path $entry.Value
        $old = Resolve-DotNetEntryPath $Member.OldPath $entry.Value
        $target = if ($Members.ContainsKey($old)) { $Members[$old] }
            elseif ((Test-FileSystemPath $current -Kind File) -or -not $Member.Selected) { continue }
            elseif (Test-FileSystemPath $old -Kind File) { $old }
            else { Resolve-RelocationMatch $current $Index.get_Value() }
        if (-not $target) { throw "No relocated project found for '$current' referenced by '$($Member.Path)' under: $($Roots -join ', ')" }
        if (-not $Members.Comparer.Equals($current,$target)) { [pscustomobject]@{ Entry = $entry; Target = $target } }
    })
    if ($edits.Count) { New-DotNetPathEditPlan $doc $edits }
}
