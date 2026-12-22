# Set-NpmScript.ps1

## Description

Adds or updates a named npm script as a string in package.json. Does not execute the command. Preserves other scripts and returns the manifest path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Configure a build command

```powershell
.\node\Package\Set-NpmScript.ps1 -Path C:\src\graph\packages\edge-module -Name build -Command "tsc -p tsconfig.json"
```
