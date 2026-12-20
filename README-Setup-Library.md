# Setup-Library.ps1

## Description

Explicitly ensures the test dependency from library/tests/dependencies.psd1 is installed for CurrentUser. Composes the module installation fragment; does not change repository trust or silently install during testing. A dry run does not access a repository when the dependency is missing.

## Samples

From the repository root:

```powershell
.\Setup-Library.ps1 -WhatIf
pnpm run setup
```
