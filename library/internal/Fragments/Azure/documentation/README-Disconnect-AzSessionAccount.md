# Disconnect-AzSessionAccount

## Description

Signs out the account identified by an explicit Az context, scoped to the current
PowerShell process. This can affect **other contexts for the same account** in
that process; it is not a single-subscription logout. Accepts the context by
parameter or pipeline. Never falls back to the ambient account. Requires
Az.Accounts for logout. Returns no success output; provider failures propagate.

## Samples

From the library root, using a context returned by
[Connect-AzSessionAccount](README-Connect-AzSessionAccount.md):

```powershell
Import-Module .\internal\Fragment.psm1
$context | Disconnect-AzSessionAccount -WhatIf
$context | Disconnect-AzSessionAccount -Confirm
```
