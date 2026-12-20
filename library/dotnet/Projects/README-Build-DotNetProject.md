# Build-DotNetProject.ps1

## Description

Builds a specified project via the .NET CLI. Returns its absolute project path on success; native output is diagnostic and failure terminates. -NoRestore suppresses automatic restore. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Build without restoring

```powershell
"C:\src\Example.Domain\Example.Domain.csproj" | .\dotnet\Projects\Build-DotNetProject.ps1 -NoRestore
```
