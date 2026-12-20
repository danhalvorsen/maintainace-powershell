# New-DotNetTestProject.ps1

## Description

Creates a new xUnit project, adds AwesomeAssertions via the NuGet fragment (default version 9.6.0) and runs tests unless -SkipTest is set. Existing matching project files are preserved without automatically repairing their dependencies. Returns the project path; first creation may restore packages.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create an xUnit project

```powershell
.\dotnet\Projects\New-DotNetTestProject.ps1 -Path C:\src\Example.Tests
```

### Initialize without executing tests

```powershell
"C:\src\Example.Tests" | .\dotnet\Projects\New-DotNetTestProject.ps1 -SkipTest
```
