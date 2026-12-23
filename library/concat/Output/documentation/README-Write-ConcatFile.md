# Write-ConcatFile.ps1

## Description

Writes selected Paths (possibly empty) under Root to OutputPath. Verifies
containment, uniqueness and linked path components, sorts by relative path, and
writes the concat snapshot format. Returns a Path/Count record only on success.

## Samples

From the repository root:

```powershell
.\library\concat\Output\Write-ConcatFile.ps1 -Root 'C:\src\graph' -Paths @('C:\src\graph\package.json') -OutputPath 'C:\src\graph\repo-concat.txt' -WhatIf
```
