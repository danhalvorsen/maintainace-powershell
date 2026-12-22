# Get-RelativePath.ps1

## Description

Returns a root-relative path with forward slash separators for two existing filesystem paths; rejects the root itself and paths outside it. Lexical containment by default; use -RejectLinks to reject linked root or descendant path components.

## Samples

For paths that may no longer exist, use [Resolve-ContainedPath](README-Resolve-ContainedPath.md) instead.

From the repository root:

```powershell
Import-Module .\library\internal\Fragment.psm1
Get-RelativePath -Root 'C:\src\graph' -Path 'C:\src\graph\package.json'
```
