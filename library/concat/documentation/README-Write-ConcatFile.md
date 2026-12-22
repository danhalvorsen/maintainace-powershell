# Write-ConcatFile.ps1

## Description

Writes the explicitly selected Paths (possibly empty) under Root to OutputPath. Verifies containment, uniqueness and linked path components, sorts by relative path, preserves the snapshot format and writes UTF-8 without BOM through a same-directory temporary file. Returns a Path/Count record only on success. Refuses overwriting unrelated files. Use the filter fragment before writing; single-writer operation, not a secret scanner.

## Samples

From the repository root:

```powershell
.\library\concat\Write-ConcatFile.ps1 -Root 'C:\src\graph' -Paths @('C:\src\graph\package.json') -OutputPath 'C:\src\graph\repo-concat.txt' -WhatIf
```
