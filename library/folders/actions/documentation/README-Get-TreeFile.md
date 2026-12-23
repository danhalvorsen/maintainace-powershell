# Get-TreeFile.ps1

## Description

Returns absolute file paths in ordinal order per root, including hidden files. ExcludeDirectories prunes exact directory names; ExcludeDirectoryContaining accepts filename wildcard markers to prune descendant directories before descent. Does not follow reparse points and rejects a linked root. Does not read file content.

This entry point delegates to the [Get-TreeFile function](../../../internal/Fragments/FileSystem/Actions/Folder/Query/documentation/README-Get-TreeFile.md).

## Samples

From the repository root:

```powershell
.\library\folders\actions\Get-TreeFile.ps1 -Root 'C:\src\graph' -ExcludeDirectories node_modules,bin,obj
```
