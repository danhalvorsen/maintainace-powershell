# Npm.Tests.ps1

## Description

Pester tests for template-backed workspace initialization, idempotence, dry runs and duplicate package-name rejection. Exercises local file generation without performing npm install.

Also covers exact-version catalog discovery, profile/layout consistency, duplicate identities, invalid selections, module exports and logging output.

## Samples

Run samples from the library root. Replace example paths with your own.

### Run npm tests

```powershell
Invoke-Pester -Path .\tests\node\Npm.Tests.ps1
```
