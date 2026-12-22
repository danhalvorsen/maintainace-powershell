# .NET project fragments

## Description

Discover, create, query, build, test and maintain projects through independently
callable fragments. Solutions and directory discovery return absolute project
paths. Package and reference modifications return the target project path;
query operations can emit a different type and therefore terminate a path
pipeline. See each script's README for its contract and examples.

## Samples

Run examples from the library root. Change the example paths to your solution.

### Project and package inventory

```powershell
"C:\src\Example\Example.slnx" |
    .\dotnet\Projects\Get-DotNetProject.ps1 |
    .\dotnet\Projects\Nuget\Get-DotNetProjectPackage.ps1 -IncludeTransitive
```

### Find project references

```powershell
"C:\src\Example\Example.slnx" |
    .\dotnet\Projects\Get-DotNetProject.ps1 |
    .\dotnet\Projects\References\Get-DotNetProjectReference.ps1
```

### Compose package and reference maintenance

```powershell
"C:\src\Example\Example.Tests\Example.Tests.csproj" |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -AddPackage AwesomeAssertions -Version 9.6.0 |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -AddPackage Scrutor |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -AddReference C:\src\Example\Example.Domain\Example.Domain.csproj |
    .\dotnet\Projects\Invoke-DotNetProject.ps1 -Query References
```

## Scripts

### Projects

- [Build-DotNetProject.ps1](documentation/README-Build-DotNetProject.md)
- [DotNetProject.ps1](documentation/README-DotNetProject.md)
- [Get-DotNetProject.ps1](documentation/README-Get-DotNetProject.md)
- [Invoke-DotNetProject.ps1](documentation/README-Invoke-DotNetProject.md)
- [New-DotNetLibraryProject.ps1](documentation/README-New-DotNetLibraryProject.md)
- [New-DotNetProject.ps1](documentation/README-New-DotNetProject.md)
- [New-DotNetTestProject.ps1](documentation/README-New-DotNetTestProject.md)
- [Test-DotNetProject.ps1](documentation/README-Test-DotNetProject.md)

### Nuget

- [Add-NuGetPackage.ps1](Nuget/documentation/README-Add-NuGetPackage.md)
- [Get-DotNetNuGetInventory.ps1](Nuget/documentation/README-Get-DotNetNuGetInventory.md)
- [Get-DotNetProjectPackage.ps1](Nuget/documentation/README-Get-DotNetProjectPackage.md)
- [Get-NuGetPackage.ps1](Nuget/documentation/README-Get-NuGetPackage.md)
- [Remove-NuGetPackage.ps1](Nuget/documentation/README-Remove-NuGetPackage.md)

### References

- [Add-DotNetProjectReference.ps1](References/documentation/README-Add-DotNetProjectReference.md)
- [Get-DotNetProjectReference.ps1](References/documentation/README-Get-DotNetProjectReference.md)
- [Remove-DotNetProjectReference.ps1](References/documentation/README-Remove-DotNetProjectReference.md)
