# Get-DotNetProjectInfo

## Description

Inspects trusted MSBuild projects without invoking restore or build targets. Emits one record per target framework with `Project`, `Framework`, `Kind`, absolute `ProjectReferences`, and direct `PackageReferences` (`Name`, `RequestedVersion`). Conditional and imported items are evaluated, including central `PackageVersion` and `VersionOverride`. A missing version is null. Versions describe declarations, not installed or transitive packages; use [Get-DotNetProjectPackage](../../../../../dotnet/Projects/Nuget/documentation/README-Get-DotNetProjectPackage.md) for restored versions and transitive NuGet packages.

`-Kind` filters the output. Test metadata takes precedence over output type. `Library` is a library output, `Console` is a non-Web-SDK `Exe` (not a guarantee of interactive behavior), `Executable` covers Web-SDK executables and `WinExe`, and `Other` covers unrecognized project types. Evaluation requires an appropriate SDK and any required imports.

## Samples

This composition combines [MSBuild evaluation](README-Get-DotNetProjectEvaluation.md), [kind classification](README-Get-DotNetProjectKind.md) and [NuGet metadata](README-Get-EvaluatedPackageReference.md).

From the library repository:

```powershell
Import-Module .\library\dotnet\MaintenancePowerShell.DotNet.psd1
$info = Get-DotNetProjectInfo -Project $project
$info.ProjectReferences
$info.PackageReferences
$info | Where-Object Kind -eq Library
& .\library\dotnet\Projects\Get-DotNetProject.ps1 -Path 'C:\src\App' | Get-DotNetProjectInfo -Kind Library
```
