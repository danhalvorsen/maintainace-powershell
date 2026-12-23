function Get-DotNetProjectEvaluation {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Project)

    $path = Get-Project $Project -AllowExplicitProj
    $query = @('msbuild',$path,'-nologo',
        '-getProperty:MSBuildProjectFullPath,TargetFramework,TargetFrameworks,OutputType,UsingMicrosoftNETSdkWeb,IsTestProject,IsTestingPlatformApplication,ManagePackageVersionsCentrally',
        '-getItem:ProjectReference,PackageReference,PackageVersion')
    $outer = Invoke-NativeCommand dotnet $query -Raw | ConvertFrom-Json -ErrorAction Stop
    if (-not $outer.Properties.TargetFrameworks) { return $outer }
    foreach ($framework in ($outer.Properties.TargetFrameworks -split ';' | Where-Object { $_ })) {
        Invoke-NativeCommand dotnet ($query + "-property:TargetFramework=$($framework.Trim())") -Raw | ConvertFrom-Json -ErrorAction Stop
    }
}
