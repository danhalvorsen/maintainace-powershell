# Remove-Folder

## Description

Removes a directory. Nonempty directories require explicit `-Recurse`; volume roots and directory links are rejected. Missing targets are a no-op and no deleted path is emitted. Uses high-impact confirmation and supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview recursive removal

```powershell
Import-Module .\internal\Fragment.psm1
Remove-Folder -Path C:\src\obsolete -Recurse -WhatIf
```
