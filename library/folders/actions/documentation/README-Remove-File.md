# Remove-File.ps1

## Description

Removes a specific file; an already absent file is a no-op. Directory targets and reparse points are rejected. Emits no deleted path. Uses high-impact confirmation and supports WhatIf.

This entry point delegates to the [Remove-File function](../../../internal/Fragments/FileSystem/Actions/File/Mutation/documentation/README-Remove-File.md).

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview deletion of generated output

```powershell
.\folders\actions\Remove-File.ps1 -Path .\repo-concat.txt -WhatIf
```
