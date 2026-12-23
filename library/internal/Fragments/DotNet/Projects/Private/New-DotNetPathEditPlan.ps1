function New-DotNetPathEditPlan {
    param([Parameter(Mandatory)]$Document, [Parameter(Mandatory)][object[]]$Edits)

    $directory = Get-PathPart $Document.Path -Part Parent
    $legacy = (Get-PathPart $Document.Path -Part Extension) -eq '.sln'
    $updated = $Document.Original
    $changes = @(foreach ($edit in ($Edits | Sort-Object { $_.Entry.Start } -Descending)) {
        $entry = $edit.Entry
        $relative = Get-PathDifference $directory $edit.Target
        if ($legacy -or $entry.Value.Contains('\')) { $relative = $relative.Replace('/','\') }
        else { $relative = $relative.Replace('\','/') }
        $replacement = if ($entry.Quote) { [Security.SecurityElement]::Escape($relative) } else { $relative }
        $updated = $updated.Remove($entry.Start,$entry.Length).Insert($entry.Start,$replacement)
        "$($Document.Path): $($entry.Value) -> $relative"
    })
    [pscustomobject]@{ Path = $Document.Path; Original = $Document.Original; Updated = $updated; Encoding = $Document.Encoding; Changes = $changes }
}
