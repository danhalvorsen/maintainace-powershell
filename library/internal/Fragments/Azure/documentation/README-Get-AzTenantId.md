# Get-AzTenantId

## Description

Returns the tenant GUID of the active Az.Accounts context, or one GUID per
context supplied by parameter or pipeline. Requires no subscription. Missing,
malformed or empty tenant IDs fail. Does not sign in or switch tenants.

## Samples

From the library root:

```powershell
Import-Module .\internal\Fragment.psm1
$tenantId = Get-AzTenantId
$context | Get-AzTenantId
```
