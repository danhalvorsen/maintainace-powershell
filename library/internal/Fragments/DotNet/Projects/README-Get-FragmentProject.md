# Get-FragmentProject.ps1

## Description

Defines the exported Get-FragmentProject function. Accepts an existing .csproj, .fsproj, .vbproj or a directory containing exactly one such project, and returns the absolute project file path. This is path validation, not multi-project discovery.

## Samples

Run samples from the library root. Replace example paths with your own.

### Resolve one .NET project

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-FragmentProject -Path C:\src\Example.Domain
```
