# Test-DotNetProject.ps1

## Description

Runs tests through the .NET CLI and returns the absolute project path on success. -NoRestore suppresses implicit restore. Test failures terminate the pipeline. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Run project tests

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" | .\dotnet\Projects\Test-DotNetProject.ps1
```
