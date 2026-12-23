# Get-DotNetProjectReference.ps1

## Description

Lists direct outgoing project references through dotnet reference list. Accepts a project path through the pipeline and returns absolute referenced project paths. Does not compute reverse dependencies or transitive closure.

## Samples

Run samples from the library root. Replace example paths with your own.

### List direct referenced projects

```powershell
Import-Module .\dotnet\MaintenancePowerShell.DotNet.psd1
"C:\src\Example.Tests\Example.Tests.csproj" | Get-DotNetProjectReference
```
