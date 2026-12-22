# MaintenancePowerShell.DotNet

## Description

Import the `.psd1` manifest. It declares the shared fragment module as a private nested dependency and exports only `Test-DotNetProject` and `Test-GitChangedDotNetProject`. The loader sources function declarations, not executable scripts. Import does not run tests, install modules, or change the caller's location.

## Samples

From the repository root:

```powershell
Import-Module .\library\dotnet\MaintenancePowerShell.DotNet.psd1
Test-GitChangedDotNetProject -RepositoryPath 'C:\src\App' -WhatIf
```
