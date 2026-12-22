# Get-GraphUser

## Description

Runs `GET /users/{UserId}` for the supplied tenant. Returns the Graph object. Accepts UserId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphUser -TenantId $tenantId -UserId $UserId
```
