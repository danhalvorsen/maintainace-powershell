# Get-DotNetSolutionProject.ps1

## Description

Lists projects in a .sln or .slnx solution using dotnet sln list. Optional -Query is a wildcard filter applied to absolute output project paths. Emits those absolute paths for other project fragments to consume.

## Samples

Run samples from the library root. Replace example paths with your own.

### Find test projects

```powershell
Import-Module .\dotnet\MaintenancePowerShell.DotNet.psd1
"C:\src\Example\Example.slnx" | Get-DotNetSolutionProject -Query "*Tests*"
```
