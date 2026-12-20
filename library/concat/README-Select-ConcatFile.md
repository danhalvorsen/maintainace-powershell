# Select-ConcatFile.ps1

## Description

Filters an absolute-path pipeline relative to Root using a version-1 concat policy. Include and Exclude are wildcard patterns on normalized relative paths. Include only narrows the allowlist; policy denies take precedence. OutputPath and linked files are excluded. Use Get-TreeFile with policy directory rules before selection; path/name filtering cannot detect secrets embedded in source.

## Samples

From the repository root:

```powershell
$policy = Get-Content .\library\templates\concat\default.json -Raw | ConvertFrom-Json -AsHashtable
$root = 'C:\src\graph'
.\library\folders\actions\Get-TreeFile.ps1 -Root $root -ExcludeDirectories $policy.excludedDirectories -ExcludeDirectoryContaining $policy.excludeDirectoryContaining |
    .\library\concat\Select-ConcatFile.ps1 -Root $root -Policy $policy -Include '*.ps1'
```
