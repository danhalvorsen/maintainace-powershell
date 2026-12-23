# Add-DotNetSolutionProject.ps1

## Description

Adds one or more projects to an existing solution through the .NET CLI. Optional -SolutionFolder specifies logical solution grouping. Returns the solution path and supports WhatIf.
Use `-InRoot` instead of `-SolutionFolder` to prevent automatic grouping.
`-NoReferences` disables recursive inclusion of referenced projects on SDKs
supporting `--include-references false`. Omitting it retains the CLI default.

The checkout script delegates to the [Add-DotNetSolutionProject fragment](../../../internal/Fragments/DotNet/Solutions/documentation/README-Add-DotNetSolutionProject.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Add a library to a solution

```powershell
"C:\src\Example\Example.slnx" | .\dotnet\Solution\Add-DotNetSolutionProject.ps1 -Project C:\src\Example\Core\Core.csproj -SolutionFolder Libraries
```
