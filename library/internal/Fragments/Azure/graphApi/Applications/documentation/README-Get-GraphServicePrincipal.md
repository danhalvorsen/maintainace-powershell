# Get-GraphServicePrincipal

## Description

Runs `GET /servicePrincipals/{ServicePrincipalId}` for the supplied tenant. Returns the Graph object. Accepts ServicePrincipalId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphServicePrincipal -TenantId $tenantId -ServicePrincipalId $ServicePrincipalId
```
