# Resolve-GraphOperation

## Description

Private helper that binds a named catalog operation to validated GUIDs and an
optional request body. Returns the method, absolute v1.0 URL, result kind and
structured body. Rejects unknown operations, extra IDs and incompatible bodies
before network access. The endpoint catalog is loaded by `Read-PowerShellDataFile`.

## Samples

Inside the fragment module:

```powershell
Resolve-GraphOperation -Operation GetGroup -Ids @{GroupId=$groupId}
```
