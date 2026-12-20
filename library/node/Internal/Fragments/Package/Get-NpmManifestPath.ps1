function Get-NpmManifestPath {
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-FragmentPath $Path -Existing
    if ([IO.Directory]::Exists($full)) { $full = Join-Path $full 'package.json' }
    if ([IO.Path]::GetFileName($full) -cne 'package.json' -or -not [IO.File]::Exists($full)) {
        throw "npm manifest not found: $full"
    }
    $full
}
