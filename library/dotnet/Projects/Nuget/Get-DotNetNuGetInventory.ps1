[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
    [string]$Path,

    [switch]$IncludeTransitive,

    [switch]$Restore
)

begin {
    $ErrorActionPreference = 'Stop'

    $getProject = Join-Path $PSScriptRoot '../Get-DotNetProject.ps1'
    $getPackage = Join-Path $PSScriptRoot 'Get-DotNetProjectPackage.ps1'
}

process {
    & $getProject -Path $Path |
        & $getPackage `
            -IncludeTransitive:$IncludeTransitive `
            -Restore:$Restore
}