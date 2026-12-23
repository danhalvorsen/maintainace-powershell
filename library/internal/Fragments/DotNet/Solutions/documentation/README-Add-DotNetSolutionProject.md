# Add-DotNetSolutionProject.ps1

## Description

Adds one or more projects to an existing solution through the .NET CLI. Optional -SolutionFolder specifies logical solution grouping. Returns the solution path and supports WhatIf.
Use `-InRoot` instead of `-SolutionFolder` to prevent automatic grouping.
`-NoReferences` disables recursive inclusion of referenced projects on SDKs
supporting `--include-references false`. Omitting it retains the CLI default.

## Samples

Run samples from the library root. Replace example paths with your own.

### Add a library to a solution

```powershell
Import-Module .\dotnet\MaintenancePowerShell.DotNet.psd1
"C:\src\Example\Example.slnx" | Add-DotNetSolutionProject -Project C:\src\Example\Core\Core.csproj -SolutionFolder Libraries
```
