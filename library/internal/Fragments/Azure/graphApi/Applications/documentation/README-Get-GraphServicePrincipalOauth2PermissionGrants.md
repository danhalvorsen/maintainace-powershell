# Get-GraphServicePrincipalOauth2PermissionGrants

## Description

Runs `GET /servicePrincipals/{ServicePrincipalId}/oauth2PermissionGrants` for the supplied tenant. Emits each item after all pages succeed. Accepts ServicePrincipalId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphServicePrincipalOauth2PermissionGrants -TenantId $tenantId -ServicePrincipalId $ServicePrincipalId
```
