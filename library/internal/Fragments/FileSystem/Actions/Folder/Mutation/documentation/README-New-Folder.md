# New-Folder

## Description

Ensures a directory exists, creating missing parent directories. Pipeline input is a path; output is the absolute directory path. Existing directories are preserved and a conflicting file is rejected. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Create a folder

```powershell
Import-Module .\internal\Fragment.psm1
"C:\src\graph\packages\edge-abstract" | New-Folder
```
