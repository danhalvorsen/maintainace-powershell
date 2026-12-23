# Add-DotNetProjectReference.ps1

## Description

Adds one or more direct project references to a target project via dotnet reference add. Project inputs can be piped; relative reference paths resolve from the caller’s current directory. Returns the target project path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Add a reference to the domain library

```powershell
Import-Module .\dotnet\MaintenancePowerShell.DotNet.psd1
"C:\src\Example.Tests\Example.Tests.csproj" | Add-DotNetProjectReference -Reference C:\src\Example.Domain\Example.Domain.csproj
```
