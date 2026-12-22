# Get-GitDirectoryProject

## Description

Lists .NET and Node project manifests in one directory under an explicit repository root. Does not walk ancestors, recurse, or invoke Git. Returns a project record per matching file, or nothing when the directory is absent. Reads Node package names using the shared strict JSON reader.

## Samples

Manifest filenames, extensions and directory-name fallbacks use the shared [Get-PathPart](../../FileSystem/Paths/documentation/README-Get-PathPart.md) function.

```powershell
Import-Module .\library\internal\Fragment.psm1
Get-GitDirectoryProject -Root $PWD -Directory 'packages\client' -Type Node
```
