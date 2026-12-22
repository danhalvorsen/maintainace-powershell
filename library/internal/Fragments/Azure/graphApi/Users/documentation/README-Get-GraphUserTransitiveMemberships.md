# Get-GraphUserTransitiveMemberships

## Description

Runs `GET /users/{UserId}/transitiveMemberOf` for the supplied tenant. Emits each item after all pages succeed. Accepts UserId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphUserTransitiveMemberships -TenantId $tenantId -UserId $UserId
```
