function Get-DotNetProjectInfo {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
        [ValidateSet('Library','Test','Console','Executable','Other')][string]$Kind
    )

    process {
        Get-DotNetProjectEvaluation $Project | ForEach-Object {
            $evaluation = $_
            [pscustomobject]@{
                Project = $evaluation.Properties.MSBuildProjectFullPath
                Framework = $evaluation.Properties.TargetFramework
                Kind = Get-DotNetProjectKind $evaluation
                ProjectReferences = @(foreach ($entry in $evaluation.Items.ProjectReference) { $entry.FullPath })
                PackageReferences = @(Get-EvaluatedPackageReference $evaluation)
            } | Where-Object { -not $Kind -or $_.Kind -eq $Kind }
        }
    }
}
