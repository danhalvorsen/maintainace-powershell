# Get-AccessibleAzSubscription

## Description

Lists subscriptions accessible to the signed-in account using Az.Accounts.
Optionally restrict the query to a tenant GUID, or pipe in an existing context
to use as the provider profile instead of the ambient profile. Emits the
provider's subscription objects (zero or more). Does not switch context or
sign in; provider failures terminate the query.

## Samples

After importing the internal Fragment module:

```powershell
Get-AccessibleAzSubscription
$context | Get-AccessibleAzSubscription -TenantId $tenantId
```
