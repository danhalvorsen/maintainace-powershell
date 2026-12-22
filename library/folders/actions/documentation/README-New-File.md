# New-File.ps1

## Description

Creates an empty file in an existing parent directory. Existing files are preserved and conflicting directory targets are rejected. Returns the absolute file path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create an empty source file

```powershell
"C:\src\graph\packages\edge-abstract\src\index.ts" | .\folders\actions\New-File.ps1
```
