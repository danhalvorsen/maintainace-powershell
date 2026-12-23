# Add-FolderFile

## Description

Composes folder creation and copying one or more source files into that folder. Source basenames must be unique. Returns the destination folder path, enabling continued folder-based composition. Preserves existing files unless `-Overwrite` is requested; supports WhatIf.

## Samples

Source-name validation and destination naming use [Get-PathPart](../../../../Paths/documentation/README-Get-PathPart.md).

Run samples from the library root. Replace example paths with your own.

### Insert a template into a module

```powershell
Import-Module .\internal\Fragment.psm1
"C:\src\graph\packages\edge-abstract" | Add-FolderFile -Files .\templates\modules\tsconfig.json
```
