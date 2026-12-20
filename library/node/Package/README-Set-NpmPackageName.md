# Set-NpmPackageName.ps1

## Description

Validates and sets the npm package name in an existing manifest. Does not rename the directory or rewrite external dependencies/lockfiles. Returns the manifest path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Set a scoped name

```powershell
.\node\Package\Set-NpmPackageName.ps1 -Path C:\src\graph\packages\edge-module -Name "@graph/edge-module"
```
