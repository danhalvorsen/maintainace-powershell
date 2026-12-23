# Remove-DotNetSolutionProject.ps1

## Description

Removes project membership by project path or project name. Does not delete the project or source files. Returns the absolute solution path and supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview removal from a solution

```powershell
Import-Module .\dotnet\MaintenancePowerShell.DotNet.psd1
"C:\src\Example\Example.slnx" | Remove-DotNetSolutionProject -Project C:\src\Example\Core\Core.csproj -WhatIf
```
