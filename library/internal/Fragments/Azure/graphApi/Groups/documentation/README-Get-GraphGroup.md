# Get-GraphGroup

## Description

Runs `GET /groups/{GroupId}` for the supplied tenant. Returns the Graph object. Accepts GroupId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphGroup -TenantId $tenantId -GroupId $GroupId
```
