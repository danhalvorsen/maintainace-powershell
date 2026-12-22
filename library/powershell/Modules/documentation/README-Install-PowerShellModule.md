# Install-PowerShellModule.ps1

## Description

Ensures an exact module version is discoverable, returning one local PSModuleInfo on success or an existing match. If absent, installs from the explicit registered repository into CurrentUser (default) or AllUsers. Scope selects the destination for new installs, not relocation of an existing match. Requires PSResourceGet and network only when installing. Preserves trust/license prompts. WhatIf does not contact the repository; returns no fabricated record.

## Samples

From the repository root:

```powershell
.\library\powershell\Modules\Install-PowerShellModule.ps1 Pester -Version 5.9.0 -Repository PSGallery -WhatIf
```
