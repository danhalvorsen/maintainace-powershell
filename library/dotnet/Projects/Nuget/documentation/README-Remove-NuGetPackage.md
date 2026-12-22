# Remove-NuGetPackage.ps1

## Description

Removes a specified package reference via the .NET CLI. Leaves project files and package cache intact. Returns target project path; supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview removing a package

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" | .\dotnet\Projects\Nuget\Remove-NuGetPackage.ps1 -PackageName AwesomeAssertions -WhatIf
```
