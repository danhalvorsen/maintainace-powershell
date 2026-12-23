# Get-Project.ps1

## Description

Defines the exported Get-Project function. Accepts an existing .csproj, .fsproj, .vbproj or a directory containing exactly one such project, and returns the absolute project file path. This is path validation, not multi-project discovery.

## Samples

`-AllowExplicitProj` also accepts an explicitly named `.proj` file. Directory discovery remains limited to C#, F# and VB project files.
For paths not known to exist, use [Test-DotNetProjectFileName](README-Test-DotNetProjectFileName.md) instead.
Directory lookup uses `Get-File -IncludeFileLinks` so a linked project entry still counts.

Run samples from the library root. Replace example paths with your own.

### Resolve one .NET project

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-Project -Path C:\src\Example.Domain
```
