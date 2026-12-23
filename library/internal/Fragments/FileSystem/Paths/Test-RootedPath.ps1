function Test-RootedPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)

    [IO.Path]::IsPathRooted($Path)
}
