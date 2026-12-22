# Get-GraphGroupMembers

## Description

Runs `GET /groups/{GroupId}/members` for the supplied tenant. Emits each item after all pages succeed. Accepts GroupId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphGroupMembers -TenantId $tenantId -GroupId $GroupId
```
