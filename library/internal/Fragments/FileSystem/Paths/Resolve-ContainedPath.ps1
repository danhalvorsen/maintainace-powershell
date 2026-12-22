function Resolve-ContainedPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Root, [Parameter(Mandatory)][string]$Path)

    $directory = Get-Path $Root -Existing
    if (-not (Test-FileSystemPath $directory -Kind Folder)) { throw "Not a directory: $directory" }
    $full = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath($Path, $directory))
    $relative = [IO.Path]::GetRelativePath($directory, $full)
    if ([IO.Path]::IsPathRooted($relative) -or $relative.Split([IO.Path]::DirectorySeparatorChar)[0] -eq '..') {
        throw "Path is not contained in root '$directory': $full"
    }
    [pscustomobject]@{ FullPath = $full; RelativePath = $relative }
}
