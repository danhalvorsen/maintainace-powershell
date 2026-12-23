# New-File

## Description

Creates a file in an existing parent directory. By default it is empty; optional `-Content` initializes a new file with UTF-8 text without a BOM or added newline. Existing files are preserved even when content is supplied. Conflicting directory targets are rejected. Returns the absolute file path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create an empty source file

```powershell
Import-Module .\internal\Fragment.psm1
"C:\src\graph\packages\edge-abstract\src\index.ts" | New-File
```
