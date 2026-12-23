function Get-NpmManifestPath {
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-Path $Path -Existing
    if (Test-FileSystemPath $full -Kind Folder) { $full = Join-Path $full 'package.json' }
    if ((Get-PathPart $full) -cne 'package.json' -or -not (Test-FileSystemPath $full -Kind File)) {
        throw "npm manifest not found: $full"
    }
    $full
}
