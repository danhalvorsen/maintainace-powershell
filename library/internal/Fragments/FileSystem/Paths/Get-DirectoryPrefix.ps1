function Get-DirectoryPrefix {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)

    $full = Get-NormalizedAbsolutePath $Path
    if ([IO.Path]::EndsInDirectorySeparator($full)) { $full } else { $full + [IO.Path]::DirectorySeparatorChar }
}
