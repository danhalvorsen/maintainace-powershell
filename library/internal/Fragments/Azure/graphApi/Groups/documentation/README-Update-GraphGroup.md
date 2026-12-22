# Update-GraphGroup

## Description

Runs `PATCH /groups/{GroupId}` for the supplied tenant. No success output. Accepts GroupId as a GUID by parameter or pipeline. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Update-GraphGroup -TenantId $tenantId -GroupId $GroupId -Body $body -WhatIf
```
