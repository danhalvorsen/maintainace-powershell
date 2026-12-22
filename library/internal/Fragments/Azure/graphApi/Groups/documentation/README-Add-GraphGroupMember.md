# Add-GraphGroupMember

## Description

Runs `POST /groups/{GroupId}/members/$ref` for the supplied tenant. No success output. Supply both object IDs by name or via matching pipeline properties. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Add-GraphGroupMember -TenantId $tenantId -GroupId $GroupId -MemberId $MemberId -WhatIf
```
