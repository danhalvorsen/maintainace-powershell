# Get-GraphAuthorizationPolicy

## Description

Runs `GET /policies/authorizationPolicy` for the supplied tenant. Returns the Graph object.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphAuthorizationPolicy -TenantId $tenantId
```
