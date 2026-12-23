function Get-Project {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [switch]$AllowExplicitProj)
    $full = Get-Path $Path -Existing
    if (Test-FileSystemPath $full -Kind Folder) {
        $projects = @(Get-File $full -IncludeFileLinks |
            Where-Object { Test-DotNetProjectFileName $_ })
        if ($projects.Count -ne 1) { throw "Expected exactly one project in directory: $full" }
        $full = $projects[0]
    }
    if (-not (Test-FileSystemPath $full -Kind File) -or
        -not (Test-DotNetProjectFileName $full -IncludeGeneric:$AllowExplicitProj)) {
        throw "Not a .NET project: $full"
    }
    $full
}
