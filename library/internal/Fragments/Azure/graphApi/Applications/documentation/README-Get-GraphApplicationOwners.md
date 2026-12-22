# Get-GraphApplicationOwners

## Description

Runs `GET /applications/{ApplicationObjectId}/owners` for the supplied tenant. Emits each item after all pages succeed. Accepts ApplicationObjectId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphApplicationOwners -TenantId $tenantId -ApplicationObjectId $ApplicationObjectId
```
