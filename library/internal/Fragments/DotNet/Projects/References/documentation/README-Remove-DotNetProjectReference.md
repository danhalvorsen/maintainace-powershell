# Remove-DotNetProjectReference.ps1

## Description

Removes one or more direct project references from the target project. Does not delete referenced projects or files. Returns the original target project path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview reference removal

```powershell
Import-Module .\dotnet\MaintenancePowerShell.DotNet.psd1
"C:\src\Example.Tests\Example.Tests.csproj" | Remove-DotNetProjectReference -Reference C:\src\Example.Domain\Example.Domain.csproj -WhatIf
```
