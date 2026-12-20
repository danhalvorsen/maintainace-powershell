function Get-FragmentProject {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-FragmentPath $Path -Existing
    if ([IO.Directory]::Exists($full)) {
        $projects = @(Get-ChildItem -LiteralPath $full -File |
            Where-Object { $_.Extension -in @('.csproj', '.fsproj', '.vbproj') })
        if ($projects.Count -ne 1) { throw "Expected exactly one project in directory: $full" }
        $full = $projects[0].FullName
    }
    if (-not (Test-Path -LiteralPath $full -PathType Leaf) -or
        [IO.Path]::GetExtension($full) -notin @('.csproj', '.fsproj', '.vbproj')) {
        throw "Not a .NET project: $full"
    }
    $full
}
