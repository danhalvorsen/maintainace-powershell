# New-File.ps1

## Description

Creates an empty file in an existing parent directory. Existing files are preserved and conflicting directory targets are rejected. Returns the absolute file path. Supports WhatIf.

This entry point delegates to the [New-File function](../../../internal/Fragments/FileSystem/Actions/File/Mutation/documentation/README-New-File.md).

## Samples

Supply `-Content '<Project/>'` to initialize a new file with literal UTF-8 text. Omitting it creates an empty file; neither form overwrites existing content.

Run samples from the library root. Replace example paths with your own.

### Create an empty source file

```powershell
"C:\src\graph\packages\edge-abstract\src\index.ts" | .\folders\actions\New-File.ps1
```
