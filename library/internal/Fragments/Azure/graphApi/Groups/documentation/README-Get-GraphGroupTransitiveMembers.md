# Get-GraphGroupTransitiveMembers

## Description

Runs `GET /groups/{GroupId}/transitiveMembers` for the supplied tenant. Emits each item after all pages succeed. Accepts GroupId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphGroupTransitiveMembers -TenantId $tenantId -GroupId $GroupId
```
