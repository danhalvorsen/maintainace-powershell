# Remove-GraphDevice

## Description

Runs `DELETE /devices/{DeviceObjectId}` for the supplied tenant. No success output. Accepts DeviceObjectId as a GUID by parameter or pipeline. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Remove-GraphDevice -TenantId $tenantId -DeviceObjectId $DeviceObjectId -WhatIf
```
