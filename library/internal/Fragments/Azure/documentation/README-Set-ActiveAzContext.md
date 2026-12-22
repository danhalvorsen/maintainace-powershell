# Set-ActiveAzContext

## Description

Selects an explicit tenant and subscription by GUID in the current PowerShell
process using Az.Accounts. Requires an authenticated account with access.
Returns the selected context only after [validation](README-Assert-AzContext.md).
Provider errors and mismatches terminate the operation; a failed check does
not undo a switch already made. `-WhatIf` returns no context and never calls Az.

## Samples

After importing the internal Fragment module:

```powershell
Set-ActiveAzContext -TenantId $tenantId -SubscriptionId $subscriptionId -WhatIf
$context = Set-ActiveAzContext -TenantId $tenantId -SubscriptionId $subscriptionId
```
