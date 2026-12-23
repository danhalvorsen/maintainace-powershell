function Get-Solution {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-Path $Path -Existing
    if (-not (Test-FileSystemPath $full -Kind File) -or
        (Get-PathPart $full -Part Extension) -notin @('.sln', '.slnx')) {
        throw "Not a .NET solution: $full"
    }
    $full
}
