function Get-DotNetTestDependencyInfo {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Project)

    $info = @(Get-DotNetProjectInfo -Project $Project)
    [pscustomobject]@{
        Project = $info[0].Project
        IsTest = $info.Kind -contains 'Test'
        References = @(foreach ($framework in $info) { $framework.ProjectReferences })
    }
}
