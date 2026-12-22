# Connect-AzSessionAccount

## Description

Signs in interactively to an explicit tenant and subscription for the current
PowerShell process. Supply both GUIDs and optionally `-UseDeviceAuthentication`
for device-code login. Requires Az.Accounts for login; does not install it or
edit a profile. Returns the context from the login only after its IDs pass
[validation](README-Assert-AzContext.md). Login and validation errors
terminate the operation. A validation failure does not undo a completed login.
`-WhatIf` returns no context and never opens a sign-in prompt.

## Samples

From the library root with target IDs supplied by the caller:

```powershell
Import-Module .\internal\Fragment.psm1
Connect-AzSessionAccount -TenantId $tenantId -SubscriptionId $subscriptionId -WhatIf
$context = Connect-AzSessionAccount -TenantId $tenantId -SubscriptionId $subscriptionId
```

For a headless terminal, add `-UseDeviceAuthentication` to the login command.
Pass the returned context to subsequent Az commands with `-DefaultProfile`.
