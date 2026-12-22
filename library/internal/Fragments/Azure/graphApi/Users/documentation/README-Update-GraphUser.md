# Update-GraphUser

## Description

Runs `PATCH /users/{UserId}` for the supplied tenant. No success output. Accepts UserId as a GUID by parameter or pipeline. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Update-GraphUser -TenantId $tenantId -UserId $UserId -Body $body -WhatIf
```
