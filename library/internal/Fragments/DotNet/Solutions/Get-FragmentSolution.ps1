function Get-FragmentSolution {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-FragmentPath $Path -Existing
    if (-not (Test-Path -LiteralPath $full -PathType Leaf) -or
        [IO.Path]::GetExtension($full) -notin @('.sln', '.slnx')) {
        throw "Not a .NET solution: $full"
    }
    $full
}
