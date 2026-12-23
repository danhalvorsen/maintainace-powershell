# Remove-DotNetSolutionProject.ps1

## Description

Removes project membership by project path or project name. Does not delete the project or source files. Returns the absolute solution path and supports WhatIf.

The checkout script delegates to the [Remove-DotNetSolutionProject fragment](../../../internal/Fragments/DotNet/Solutions/documentation/README-Remove-DotNetSolutionProject.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview removal from a solution

```powershell
"C:\src\Example\Example.slnx" | .\dotnet\Solution\Remove-DotNetSolutionProject.ps1 -Project C:\src\Example\Core\Core.csproj -WhatIf
```
