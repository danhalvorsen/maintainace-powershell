# Get-DotNetProjectExtension

## Description

Emits the supported C#, F# and Visual Basic project extensions as individual strings, including the leading dot. `-IncludeGeneric` also emits `.proj`. Does not access the filesystem.

## Samples

```powershell
Get-DotNetProjectExtension -IncludeGeneric | ForEach-Object { ":(icase)*$_" }
```
