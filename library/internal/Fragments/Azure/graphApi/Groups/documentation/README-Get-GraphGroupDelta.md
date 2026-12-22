# Get-GraphGroupDelta

## Description

Runs `GET /groups/delta` for the supplied tenant. Returns Items and a tenant-bound Checkpoint; pass -Checkpoint to resume.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphGroupDelta -TenantId $tenantId
```
