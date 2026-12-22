# GraphRequest.Tests.ps1

## Description

Offline checks for catalog binding, reference-safe membership changes, mutation
preview, pagination and delta checkpoint isolation. Named operation tests check
pipeline binding and safe membership deletion. No Graph session is needed.

## Samples

From the repository root with the pinned Pester module:

```powershell
Invoke-Pester .\library\tests\internal\Fragments\Azure\graphApi\GraphRequest.Tests.ps1
```
