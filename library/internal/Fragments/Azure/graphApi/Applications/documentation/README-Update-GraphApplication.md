# Update-GraphApplication

## Description

Runs `PATCH /applications/{ApplicationObjectId}` for the supplied tenant. No success output. Accepts ApplicationObjectId as a GUID by parameter or pipeline. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Update-GraphApplication -TenantId $tenantId -ApplicationObjectId $ApplicationObjectId -Body $body -WhatIf
```
