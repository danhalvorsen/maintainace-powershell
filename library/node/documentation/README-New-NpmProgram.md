# New-NpmProgram.ps1

## Description

Initializes application/ inside an existing compatible npm workspace. `-Name` defaults to application. Checks workspace name conflicts, delegates package creation and returns package.json path. Supports WhatIf.

## Samples

Run samples from the library root. Replace example paths with your own.

### Initialize workspace application

```powershell
.\node\New-NpmProgram.ps1 -Root C:\src\graph -Name "@graph/application"
```
