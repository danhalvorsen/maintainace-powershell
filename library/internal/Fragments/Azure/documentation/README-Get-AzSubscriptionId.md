# Get-AzSubscriptionId

## Description

Returns the subscription GUID of the active Az.Accounts context, or one GUID
per supplied context. A tenant-only context, malformed ID or empty GUID fails;
the function never selects a subscription or changes the current context.

## Samples

From the library root:

```powershell
Import-Module .\internal\Fragment.psm1
$subscriptionId = Get-AzSubscriptionId
$context | Get-AzSubscriptionId
```
