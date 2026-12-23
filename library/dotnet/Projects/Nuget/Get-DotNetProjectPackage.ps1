[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
    [string]$Project,

    [switch]$IncludeTransitive,

    [switch]$Restore
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    $getPackage = Join-Path $PSScriptRoot 'Get-NuGetPackage.ps1'
}

process {
    $projectPath = Get-Path $Project -Existing

    $report = & $getPackage `
        -Project $projectPath `
        -IncludeTransitive:$IncludeTransitive `
        -Restore:$Restore

    foreach ($projectEntry in $report.projects) {
        foreach ($framework in $projectEntry.frameworks) {
            $groups = @(
                @{
                    Kind = 'Direct'
                    Packages = $framework.topLevelPackages
                }
                @{
                    Kind = 'Transitive'
                    Packages = $framework.transitivePackages
                }
            )

            foreach ($group in $groups) {
                foreach ($package in $group.Packages) {
                    [PSCustomObject]@{
                        Project          = $projectPath
                        Framework        = $framework.framework
                        Package          = $package.id
                        RequestedVersion = $package.requestedVersion
                        ResolvedVersion  = $package.resolvedVersion
                        Kind             = $group.Kind
                    }
                }
            }
        }
    }
}