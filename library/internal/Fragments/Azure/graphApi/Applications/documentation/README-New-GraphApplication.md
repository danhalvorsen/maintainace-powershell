# New-GraphApplication

## Description

Runs `POST /applications` for the supplied tenant. Returns the Graph object. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
New-GraphApplication -TenantId $tenantId -Body $body -WhatIf
```
