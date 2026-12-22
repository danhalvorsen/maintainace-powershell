# Get-GraphConditionalAccessPolicies

## Description

Runs `GET /identity/conditionalAccess/policies` for the supplied tenant. Emits each item after all pages succeed.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphConditionalAccessPolicies -TenantId $tenantId
```
