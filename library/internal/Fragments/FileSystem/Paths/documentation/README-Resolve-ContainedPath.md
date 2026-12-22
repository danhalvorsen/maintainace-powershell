# Resolve-ContainedPath

## Description

Returns `FullPath` and native `RelativePath` for an absolute or root-relative filesystem path. The root must exist; the target may have been deleted. The root itself yields `.`. Rejects paths outside the root, including sibling directories with a common name prefix. This is a lexical check, not link validation; use [Get-RelativePath](README-Get-RelativePath.md) with `-RejectLinks` for existing descendants.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
Resolve-ContainedPath -Root $PWD -Path 'src\deleted.txt'
```
