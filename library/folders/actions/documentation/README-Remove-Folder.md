# Remove-Folder.ps1

## Description

Removes a directory. Nonempty directories require explicit `-Recurse`; volume roots and directory links are rejected. Missing targets are a no-op and no deleted path is emitted. Uses high-impact confirmation and supports WhatIf.

This entry point delegates to the [Remove-Folder function](../../../internal/Fragments/FileSystem/Actions/Folder/Mutation/documentation/README-Remove-Folder.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview recursive removal

```powershell
.\folders\actions\Remove-Folder.ps1 -Path C:\src\obsolete -Recurse -WhatIf
```
