# Test-GitChangedDotNetProject

## Description

Exported workflow composing the module's Git dependency with `Test-DotNetProject`. The [checkout script and usage guide](../../dotnet-test/runChangedProjects/documentation/README-Test-GitChangedDotNetProject.md) describe selection, output and failure behavior.

## Samples

```powershell
Import-Module .\library\dotnet\MaintenancePowerShell.DotNet.psd1
Test-GitChangedDotNetProject -RepositoryPath 'C:\src\App' -StagedOnly -WhatIf
Test-GitChangedDotNetProject -RepositoryPath 'C:\src\App' -DependentTests -WhatIf
Test-GitChangedDotNetProject -RepositoryPath 'C:\src\App' -Verbosity detailed
```
