# Test-DotNetProject

## Description

Exported test function for an explicit project. The [checkout script](../../Projects/documentation/README-Test-DotNetProject.md) delegates to this implementation with the same pipeline and preview behavior.

## Samples

```powershell
Import-Module .\library\dotnet\MaintenancePowerShell.DotNet.psd1
'C:\src\App\Tests\Tests.csproj' | Test-DotNetProject -NoRestore
'C:\src\App\Tests\Tests.csproj' | Test-DotNetProject -Verbosity minimal
```
