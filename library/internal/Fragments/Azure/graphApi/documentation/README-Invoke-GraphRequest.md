# Invoke-GraphRequest

## Description

For new compositions, prefer the [named operation functions](../README.md).
This lower-level interface remains available to existing callers.

Executes one named operation from the [v1.0 endpoint catalog](../Endpoints.psd1)
using Microsoft.Graph.Authentication. Supply the intended tenant GUID. The caller
must already have a Graph **Global** session for that tenant with the permissions,
roles and licenses required by the endpoint. `/me` requires delegated login.
The fragment does not sign in, request permissions or install modules.

Use the catalog key for `-Operation`. Pass path placeholders as GUIDs in `-Ids`
(directory object IDs, not client IDs or device registration IDs). Use `-Body`
for object creates/updates only; Graph validates the endpoint-specific properties.
For `AddGroupMember`, supply `GroupId` and `MemberId`; the fragment builds the
reference body. `RemoveGroupMember` removes the reference, not the directory object.
Do not log or persist password-bearing user creation bodies.

Object reads/creates return the provider object. Lists emit one item per result
after all pages succeed; large inventories are buffered in memory. No-content
mutations return no output. Writes support `-Confirm` and `-WhatIf`; preview
validates inputs without a Graph session. Read operations contact Graph even
when `-WhatIf` is set. Errors terminate; no missing or unauthorized object is
reported as a successful empty inventory.

Delta operations return **one** object with `Items` and `Checkpoint`. Treat
checkpoints as sensitive opaque data. Save the new checkpoint only after
processing its entire batch; never reuse it across tenants or operations. If
Graph expires the checkpoint, explicitly restart the initial sync. The catalog
uses fixed, unfiltered queries; it does not accept arbitrary URLs or OData.

## Samples

From the library root with target IDs supplied by your workflow:

```powershell
Import-Module .\internal\Fragment.psm1
(Import-PowerShellDataFile .\internal\Fragments\Azure\graphApi\Endpoints.psd1).Keys | Sort-Object
Invoke-GraphRequest -TenantId $tenantId -Operation GetUser -Ids @{UserId=$userId}
Invoke-GraphRequest -TenantId $tenantId -Operation ListGroupOwners -Ids @{GroupId=$groupId}
Invoke-GraphRequest -TenantId $tenantId -Operation AddGroupMember `
    -Ids @{GroupId=$groupId; MemberId=$userId} -WhatIf

$batch = Invoke-GraphRequest -TenantId $tenantId -Operation GetUsersDelta
# After successfully processing $batch.Items:
$next = Invoke-GraphRequest -TenantId $tenantId -Operation GetUsersDelta -Checkpoint $batch.Checkpoint
```
