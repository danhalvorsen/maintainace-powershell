# Get-DotNetProjectPackage.ps1

## Description

Flattens the existing Get-NuGetPackage report to one object per project/framework/package usage, with Project, Framework, Package, RequestedVersion, ResolvedVersion and Kind (Direct/Transitive). Accept actual project file paths. -IncludeTransitive includes transitive packages; -Restore explicitly restores if needed.

## Samples

Run samples from the library root. Replace example paths with your own.

### Read project package versions

```powershell
"C:\src\Example.Domain\Example.Domain.csproj" | .\dotnet\Projects\Nuget\Get-DotNetProjectPackage.ps1 -IncludeTransitive
```
