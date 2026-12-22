function Get-Solution {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-Path $Path -Existing
    if (-not (Test-Path -LiteralPath $full -PathType Leaf) -or
        [IO.Path]::GetExtension($full) -notin @('.sln', '.slnx')) {
        throw "Not a .NET solution: $full"
    }
    $full
}
