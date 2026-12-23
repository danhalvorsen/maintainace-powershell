# Test-DotNetProject.ps1

## Description

Runs tests through the .NET CLI and returns the absolute project path on success. `-NoRestore` suppresses implicit restore, and `-Verbosity` sets `dotnet test --verbosity`. Test failures terminate the pipeline. Supports WhatIf.

## Samples

This checkout entry point delegates to the [outer module command](../../Commands/documentation/README-Test-DotNetProject.md).

An explicit `.proj` file is also supported if it implements the MSBuild test target.

Run samples from the library root. Replace example paths with your own.

### Run project tests

```powershell
"C:\src\Example.Tests\Example.Tests.csproj" | .\dotnet\Projects\Test-DotNetProject.ps1
```
