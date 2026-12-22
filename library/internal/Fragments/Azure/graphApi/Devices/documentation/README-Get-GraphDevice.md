# Get-GraphDevice

## Description

Runs `GET /devices/{DeviceObjectId}` for the supplied tenant. Returns the Graph object. Accepts DeviceObjectId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphDevice -TenantId $tenantId -DeviceObjectId $DeviceObjectId
```
