function Get-NewOutputPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [string]$Extension)

    $full = Get-Path $Path
    if (Test-FileSystemPath $full) { throw "Export destination already exists: $full" }
    if (-not (Test-FileSystemPath (Get-PathPart $full -Part Parent -PreserveTrailingSeparator) -Kind Folder)) {
        throw "Export destination requires an existing parent directory: $full"
    }
    if ($Extension -and (Get-PathPart $full -Part Extension -PreserveTrailingSeparator) -ne $Extension) {
        throw "Expected a $Extension destination: $full"
    }
    $full
}
