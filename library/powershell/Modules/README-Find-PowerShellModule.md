# Find-PowerShellModule.ps1

## Description

Queries an explicitly selected registered PSResourceGet repository for an exact module name and version. Returns provider PSResourceInfo records. Requires network access and PSResourceGet; no installation or repository trust changes.

## Samples

From the repository root:

```powershell
.\library\powershell\Modules\Find-PowerShellModule.ps1 Pester -Version 5.9.0 -Repository PSGallery
```
