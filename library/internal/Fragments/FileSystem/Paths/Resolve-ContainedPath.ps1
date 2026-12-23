function Resolve-ContainedPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Root, [Parameter(Mandatory)][string]$Path)

    $directory = Get-Path $Root -Existing
    if (-not (Test-FileSystemPath $directory -Kind Folder)) { throw "Not a directory: $directory" }
    $full = Get-NormalizedAbsolutePath (Resolve-PathFromBase $directory $Path)
    $relative = Get-PathDifference $directory $full
    if ((Test-RootedPath $relative) -or $relative.Split((Get-PathSeparator))[0] -eq '..') {
        throw "Path is not contained in root '$directory': $full"
    }
    [pscustomobject]@{ FullPath = $full; RelativePath = $relative }
}
