function Get-PathSeparator {
    [CmdletBinding()]
    param([switch]$PathList)

    if ($PathList) { [IO.Path]::PathSeparator } else { [IO.Path]::DirectorySeparatorChar }
}
