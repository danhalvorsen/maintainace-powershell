# Get-GitChangedDotNetProjectPath

## Description

Resolves change records for one repository to distinct absolute project paths. A project-file change selects that manifest, including a removed manifest path. Other changes use the nearest .NET owners. No solution filtering or build occurs.

## Samples

Removed manifests are identified by [filename](../../../../DotNet/Projects/documentation/README-Test-DotNetProjectFileName.md), not by opening the file.

```powershell
$root = Get-GitRoot .
Get-GitChangedDotNetProjectPath -RepositoryPath $root -Changes @(Get-GitChange -RepositoryPath $root)
```
