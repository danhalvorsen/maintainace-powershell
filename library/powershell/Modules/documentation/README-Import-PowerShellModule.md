# Import-PowerShellModule.ps1

## Description

Imports the exact locally discoverable module version into the current PowerShell session and returns PSModuleInfo. Import executes its initialization code; call only for trusted modules. No installation or network lookup. WhatIf performs discovery only.

## Samples

From the repository root:

```powershell
.\library\powershell\Modules\Import-PowerShellModule.ps1 Pester -Version 5.9.0 -WhatIf
```
