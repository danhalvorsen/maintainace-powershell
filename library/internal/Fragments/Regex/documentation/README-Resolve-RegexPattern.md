# Resolve-RegexPattern

## Description

Builds a reusable .NET `Regex` instance from a pattern with explicit options
for case sensitivity and multiline behavior.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
$regex = Resolve-RegexPattern -Pattern '^[a-z0-9._-]+$'
```
