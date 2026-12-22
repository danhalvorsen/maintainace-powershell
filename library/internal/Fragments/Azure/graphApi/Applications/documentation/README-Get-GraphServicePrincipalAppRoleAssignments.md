# Get-GraphServicePrincipalAppRoleAssignments

## Description

Runs `GET /servicePrincipals/{ServicePrincipalId}/appRoleAssignments` for the supplied tenant. Emits each item after all pages succeed. Accepts ServicePrincipalId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphServicePrincipalAppRoleAssignments -TenantId $tenantId -ServicePrincipalId $ServicePrincipalId
```
