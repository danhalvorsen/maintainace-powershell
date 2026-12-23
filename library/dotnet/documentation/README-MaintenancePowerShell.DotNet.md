# MaintenancePowerShell.DotNet

## Description

Import the `.psd1` manifest. It declares the shared fragment module as a nested dependency and exports `Get-DotNetProjectInfo`, `Test-DotNetProject` and `Test-GitChangedDotNetProject`. The loader sources function declarations, not executable scripts. Import does not run tests, install modules, or change the caller's location.

## Samples

The module also exports [Build-GitChangedSolutionProject](../Commands/documentation/README-Build-GitChangedSolutionProject.md) for solution-scoped builds without running tests.

From the repository root:

```powershell
Import-Module .\library\dotnet\MaintenancePowerShell.DotNet.psd1
Test-GitChangedDotNetProject -RepositoryPath 'C:\src\App' -WhatIf
```
