function Get-Project {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [switch]$AllowExplicitProj)
    $full = Get-Path $Path -Existing
    $extensions = @('.csproj', '.fsproj', '.vbproj')
    if (Test-FileSystemPath $full -Kind Folder) {
        $projects = @(Get-ChildItem -LiteralPath $full -File |
            Where-Object { $_.Extension -in $extensions })
        if ($projects.Count -ne 1) { throw "Expected exactly one project in directory: $full" }
        $full = $projects[0].FullName
    } elseif ($AllowExplicitProj) { $extensions += '.proj' }
    if (-not (Test-FileSystemPath $full -Kind File) -or
        (Get-PathPart $full -Part Extension) -notin $extensions) {
        throw "Not a .NET project: $full"
    }
    $full
}
