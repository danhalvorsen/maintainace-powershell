function Get-DotNetPathReplacementPlan {
    param([string]$Owner, [string]$OldPath, [string]$NewPath)

    $old = Get-Path $OldPath
    $new = Get-Project $NewPath
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    if ($comparer.Equals($Owner,$new)) { throw "Cannot reference the project itself: $Owner" }
    $doc = Read-DotNetPathDocument $Owner
    $edits = @(foreach ($entry in Get-DotNetPathEntry $Owner $doc.Original) {
        $current = Resolve-DotNetEntryPath $Owner $entry.Value
        if ($comparer.Equals($current,$old)) {
            [pscustomobject]@{ Entry = $entry; Target = $new }
        } elseif ($comparer.Equals($current,$new)) { throw "Destination already present in ${Owner}: $new" }
    })
    if (-not $edits.Count) { throw "No literal project path '$old' in '$Owner'." }
    if (-not $comparer.Equals($old,$new)) { New-DotNetPathEditPlan $doc $edits }
}
