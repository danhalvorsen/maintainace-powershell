# Copy-File.ps1

## Description

Copies one existing file to an explicit destination file path. The destination parent must exist. An existing destination is preserved unless `-Overwrite` is supplied. Returns the absolute destination path; supports WhatIf.

This entry point delegates to the [Copy-File function](../../../internal/Fragments/FileSystem/Actions/File/Mutation/documentation/README-Copy-File.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Copy a TypeScript template

```powershell
.\folders\actions\Copy-File.ps1 -Path .\templates\modules\tsconfig.json -Destination C:\src\graph\packages\edge-abstract\tsconfig.json
```
