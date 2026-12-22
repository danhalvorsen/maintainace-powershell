# Get-GraphApplication

## Description

Runs `GET /applications/{ApplicationObjectId}` for the supplied tenant. Returns the Graph object. Accepts ApplicationObjectId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphApplication -TenantId $tenantId -ApplicationObjectId $ApplicationObjectId
```
