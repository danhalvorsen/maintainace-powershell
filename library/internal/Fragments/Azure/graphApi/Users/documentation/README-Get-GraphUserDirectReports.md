# Get-GraphUserDirectReports

## Description

Runs `GET /users/{UserId}/directReports` for the supplied tenant. Emits each item after all pages succeed. Accepts UserId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphUserDirectReports -TenantId $tenantId -UserId $UserId
```
