# Insert-File.ps1

## Description

Composes folder creation and copying one or more source files into that folder. Source basenames must be unique. Returns the destination folder path, enabling continued folder-based composition. Preserves existing files unless `-Overwrite` is requested; supports WhatIf.

This entry point delegates to the [Add-FolderFile function](../../../internal/Fragments/FileSystem/Actions/Folder/Mutation/documentation/README-Add-FolderFile.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Insert a template into a module

```powershell
"C:\src\graph\packages\edge-abstract" | .\folders\actions\Insert-File.ps1 -Files .\templates\modules\tsconfig.json
```
