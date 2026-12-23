# Get-TreeFile

## Description

Returns absolute file paths in ordinal order per root, including hidden files. ExcludeDirectories prunes exact directory names; ExcludeDirectoryContaining accepts filename wildcard markers to prune descendant directories before descent. Does not follow reparse points and rejects a linked root. Does not read file content.

## Samples

From the library root:

```powershell
Import-Module .\internal\Fragment.psm1
Get-TreeFile -Root 'C:\src\graph' -ExcludeDirectories node_modules,bin,obj
```
