# Get-GraphGroupOwners

## Description

Runs `GET /groups/{GroupId}/owners` for the supplied tenant. Emits each item after all pages succeed. Accepts GroupId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphGroupOwners -TenantId $tenantId -GroupId $GroupId
```
