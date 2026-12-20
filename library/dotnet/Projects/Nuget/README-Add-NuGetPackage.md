# Add-NuGetPackage.ps1

## Description

Adds or updates a package reference through dotnet package add. PackageName is mandatory; optional Version pins a version. Project accepts pipeline input and defaults to the current directory (which must resolve to one supported project). -NoRestore suppresses automatic restore. Returns project path; supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Add a pinned package

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" | .\dotnet\Projects\Nuget\Add-NuGetPackage.ps1 -PackageName AwesomeAssertions -Version 9.6.0
```
