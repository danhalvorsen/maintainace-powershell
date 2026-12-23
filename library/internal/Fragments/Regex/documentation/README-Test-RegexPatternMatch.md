# Test-RegexPatternMatch

## Description

Checks whether input text matches a regex pattern. Accepts either a pattern
string (compiled through `Resolve-RegexPattern`) or a pre-built regex instance.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
'module-name' | Test-RegexPatternMatch -Pattern '^[a-z-]+$'
```
