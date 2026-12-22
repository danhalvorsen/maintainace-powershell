# Remove-GraphGroupMember

## Description

Runs `DELETE /groups/{GroupId}/members/{MemberId}/$ref` for the supplied tenant. No success output. Supply both object IDs by name or via matching pipeline properties. Supports -WhatIf and -Confirm.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Remove-GraphGroupMember -TenantId $tenantId -GroupId $GroupId -MemberId $MemberId -WhatIf
```
