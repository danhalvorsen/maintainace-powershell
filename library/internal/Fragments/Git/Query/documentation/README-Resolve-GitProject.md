# Resolve-GitProject

## Description

Consumes paths, `FullName` objects, or [Git changes](README-Get-GitChange.md). Relative inputs are resolved from the repository root, not the current subdirectory. Walks up to the **nearest** directory with a manifest matching `-Type` (`All`, `DotNet` or `Node`); emits all matching manifests at that level, once per pipeline. Uses the current filesystem even for deleted paths. Paths under `node_modules` and paths with no owner yield no records.

Records contain `Name`, `Type`, `ProjectFile` and `Directory`; the last two are relative to the repository root. Recognizes `.csproj`, `.fsproj`, `.vbproj`, `.proj` and `package.json`. Invalid package JSON fails explicitly. This is path ownership, not transitive project-reference or workspace dependency analysis.

## Samples

The resolver composes [Resolve-ContainedPath](../../../FileSystem/Paths/documentation/README-Resolve-ContainedPath.md)
with [Get-GitDirectoryProject](README-Get-GitDirectoryProject.md) while walking to the nearest owner using [Get-PathPart](../../../FileSystem/Paths/documentation/README-Get-PathPart.md) for parent paths.

Run from the root of the repository to build. Review the project list before invoking build or test scripts:

```powershell
Import-Module 'C:\src\maintainace-powershell\library\internal\Fragment.psm1'
Get-GitChange | Resolve-GitProject
Get-GitChange | Resolve-GitProject -Type DotNet | ForEach-Object { dotnet build $_.ProjectFile }
Get-GitChange -BaseBranch main | Resolve-GitProject -Type Node | ForEach-Object { npm --prefix $_.Directory test }
```
