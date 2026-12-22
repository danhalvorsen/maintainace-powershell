# Invoke-NpmScript.ps1

## Description

Executes a named npm script for a package directory or manifest. Script execution can have arbitrary project-defined effects and supports WhatIf to preview the invocation. Native output is diagnostic; success output is the manifest path.

## Samples

Run samples from the library root. Replace example paths with your own.

### Run the declared build command

```powershell
.\node\Invoke-NpmScript.ps1 -Path C:\src\graph\packages\edge-module -Name build
```
