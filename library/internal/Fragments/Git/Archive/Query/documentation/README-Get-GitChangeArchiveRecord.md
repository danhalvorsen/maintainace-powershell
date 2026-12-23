# Get-GitChangeArchiveRecord

## Description

Projects working-tree Git changes into archive-manifest records with `Status`,
`Path` and `Archived` fields. The output is intended for archive workflows that
capture changed files and mark archived entries afterward.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
Get-GitChangeArchiveRecord -RepositoryPath . -NoRenames
```
