# Copy-File

## Description

Copies one existing file to an explicit destination file path. The destination parent must exist. An existing destination is preserved unless `-Overwrite` is supplied. Returns the absolute destination path; supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Copy a TypeScript template

```powershell
Import-Module .\internal\Fragment.psm1
Copy-File -Path .\templates\modules\tsconfig.json -Destination C:\src\graph\packages\edge-abstract\tsconfig.json
```
