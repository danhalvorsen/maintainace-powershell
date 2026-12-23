# Get-GitChange

## Description

Reads Git's NUL-delimited status from the root of the current or explicitly named repository. Working-tree records contain `Path` (relative to the repository), `RepositoryPath`, `IsStaged` and `IsUnstaged`. An untracked file is unstaged; a tracked file can be both. `-StagedOnly` and `-UnstagedOnly` are alternative filters. Renames report the destination path; ignored files are omitted.

Use `-BaseBranch` instead of either filter to compare the merge base with committed `HEAD`. Those records have `Scope` rather than staged/unstaged flags. A clean result emits nothing; invalid revisions and Git failures throw.

## Samples

Both query modes use [Invoke-GitCommand](../../Command/documentation/README-Invoke-GitCommand.md) and the [private NUL record splitter](../../Private/documentation/README-Split-GitNullRecord.md).

```powershell
Import-Module .\library\internal\Fragment.psm1
Get-GitChange -StagedOnly
$changes = @(Get-GitChange)
$changes | Where-Object IsStaged
$changes | Where-Object IsUnstaged
Get-GitChange -RepositoryPath 'C:\src\app' -BaseBranch main | Resolve-GitProject -Type Node
```
