# Get-ActiveAzContext

## Description

Reads the active Az.Accounts context, or the locally available contexts with
`-ListAvailable`. An optional tenant GUID filters either result. Emits the
original context objects; no matching context means no output. Reading contexts
does not authenticate, validate access, or switch subscriptions.

## Samples

After importing the internal Fragment module:

```powershell
Get-ActiveAzContext
Get-ActiveAzContext -ListAvailable -TenantId $tenantId
```
