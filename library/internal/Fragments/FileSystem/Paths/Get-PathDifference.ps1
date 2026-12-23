function Get-PathDifference {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$BaseDirectory, [Parameter(Mandatory)][string]$Path)

    [IO.Path]::GetRelativePath($BaseDirectory, $Path)
}
