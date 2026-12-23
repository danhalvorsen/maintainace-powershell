# Get-RegexPatternMatch

## Description

Returns regex matches for input text as structured records (`Value`, `Index`,
`Length`, `Groups`). Accepts either a pattern string or a pre-built regex
instance.

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
'v1.2.3' | Get-RegexPatternMatch -Pattern '\d+' 
```
