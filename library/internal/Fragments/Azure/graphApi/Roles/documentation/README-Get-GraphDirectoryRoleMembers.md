# Get-GraphDirectoryRoleMembers

## Description

Runs `GET /directoryRoles/{DirectoryRoleId}/members` for the supplied tenant. Emits each item after all pages succeed. Accepts DirectoryRoleId as a GUID by parameter or pipeline.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphDirectoryRoleMembers -TenantId $tenantId -DirectoryRoleId $DirectoryRoleId
```
