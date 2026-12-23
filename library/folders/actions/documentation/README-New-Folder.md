# New-Folder.ps1

## Description

Ensures a directory exists, creating missing parent directories. Pipeline input is a path; output is the absolute directory path. Existing directories are preserved and a conflicting file is rejected. Supports WhatIf.

This entry point delegates to the [New-Folder function](../../../internal/Fragments/FileSystem/Actions/Folder/Mutation/documentation/README-New-Folder.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Create a folder

```powershell
"C:\src\graph\packages\edge-abstract" | .\folders\actions\New-Folder.ps1
```
