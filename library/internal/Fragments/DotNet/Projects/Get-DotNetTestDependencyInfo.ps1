function Get-DotNetTestDependencyInfo {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Project)

    $path = Get-Project $Project -AllowExplicitProj
    $argsForQuery = @('msbuild',$path,'-nologo','-getProperty:IsTestProject,IsTestingPlatformApplication,TargetFrameworks','-getItem:ProjectReference,PackageReference')
    $outer = Invoke-NativeCommand dotnet $argsForQuery -Raw | ConvertFrom-Json -ErrorAction Stop
    $evaluations = @(
        $outer
        foreach ($framework in ($outer.Properties.TargetFrameworks -split ';' | Where-Object { $_ })) {
            Invoke-NativeCommand dotnet ($argsForQuery + "-property:TargetFramework=$framework") -Raw | ConvertFrom-Json -ErrorAction Stop
        }
    )
    $isTest = $false
    $references = @(foreach ($evaluation in $evaluations) {
        if ($evaluation.Properties.IsTestProject -eq 'true' -or
            $evaluation.Properties.IsTestingPlatformApplication -eq 'true' -or
            (-not $evaluation.Properties.IsTestProject -and $evaluation.Items.PackageReference.Identity -contains 'Microsoft.NET.Test.Sdk')) {
            $isTest = $true
        }
        foreach ($reference in $evaluation.Items.ProjectReference) { $reference.FullPath }
    })
    [pscustomobject]@{ Project = $path; IsTest = $isTest; References = $references }
}
