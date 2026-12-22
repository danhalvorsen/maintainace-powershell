# Remove-File.ps1

## Description

Removes a specific file; an already absent file is a no-op. Directory targets and reparse points are rejected. Emits no deleted path. Uses high-impact confirmation and supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Preview deletion of generated output

```powershell
.\folders\actions\Remove-File.ps1 -Path .\repo-concat.txt -WhatIf
```
