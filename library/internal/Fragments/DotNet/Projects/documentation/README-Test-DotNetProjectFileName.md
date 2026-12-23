# Test-DotNetProjectFileName

## Description

Checks a literal path string against the supported project extensions, case-insensitively, without checking existence. Emits one Boolean per input. Generic `.proj` files require `-IncludeGeneric`. Use `Get-Project` when the caller requires a verified existing project instead.

## Samples

```powershell
$changes | Where-Object { Test-DotNetProjectFileName $_.Path -IncludeGeneric }
```
