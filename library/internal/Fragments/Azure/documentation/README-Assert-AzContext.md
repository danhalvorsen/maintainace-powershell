# Assert-AzContext

## Description

Validates one supplied Azure context per pipeline item. Pass the intended
tenant and subscription GUIDs explicitly. If `Tenant.Id` and `Subscription.Id`
both match, the function emits the original context unchanged; otherwise it
throws without emitting that item. If no item enters the pipeline, nothing is
validated. The check neither signs in nor verifies credentials or permissions.
It delegates ID extraction to [Get-AzTenantId](README-Get-AzTenantId.md) and
[Get-AzSubscriptionId](README-Get-AzSubscriptionId.md) using the supplied context.
It does not load Az modules or read or change the active context.

## Samples

From the library root, with an existing Az session and target IDs supplied by
the caller, validate a specific context before using it for a resource query:

```powershell
Import-Module .\internal\Fragment.psm1
$context = Assert-AzContext -Context (Get-AzContext) `
    -TenantId $tenantId -SubscriptionId $subscriptionId
Get-AzResourceGroup -DefaultProfile $context -ErrorAction Stop
```

Using `-Context` explicitly also rejects a missing session (`$null`) before the
query. The Az cmdlets in this example are not dependencies of the validator.
