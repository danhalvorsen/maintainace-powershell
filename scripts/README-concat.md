# concat.ps1

## Description

Compatibility wrapper forwarding all parameters to the canonical root concat composition. Same filtering, output, WhatIf and Confirm semantics.

## Samples

From the repository root:

```powershell
.\scripts\concat.ps1 -Root 'C:\src\graph' -Include '*.ps1' -WhatIf
```
