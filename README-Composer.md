# Composer.ps1

## Description

Runs a selected advanced PowerShell script with a parameter hashtable. `-Logging` controls verbose diagnostics. It forwards explicitly requested WhatIf/Confirm when supported and returns the child script’s success output. It does not implement domain operations.

## Samples

Run samples from the repository root. Replace example paths with your own.

### Preview workspace initialization

```powershell
.\Composer.ps1 -ScriptPath .\library\node\New-NpmWorkspace.ps1 -Parameters @{ Path='C:\src\graph'; Modules=@('edge-abstract','edge-module') } -Logging -WhatIf
```
