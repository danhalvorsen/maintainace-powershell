# Select-ConcatFile.ps1

## Description

Filters an absolute-path pipeline relative to Root using a version-1 concat policy. Include and Exclude are wildcard patterns on normalized relative paths. `FileExtension` (alias `FileExtensionFilter`) adds an explicit extension filter (`ps1` or `.ps1`). Include only narrows the allowlist; policy denies take precedence. OutputPath and linked files are excluded. Regex matching is handled internally through reusable regex fragments; users provide only stable filter values. Use Get-TreeFile with policy directory rules before selection; path/name filtering cannot detect secrets embedded in source.

## Samples

From the repository root:

```powershell
$policy = Get-Content .\library\templates\concat\default.json -Raw | ConvertFrom-Json -AsHashtable
$root = 'C:\src\graph'
.\library\folders\actions\Get-TreeFile.ps1 -Root $root -DirectoryFilter $policy.excludedDirectories -ExcludeDirectoryContaining $policy.excludeDirectoryContaining |
    .\library\concat\Select-ConcatFile.ps1 -Root $root -Policy $policy -FileExtensionFilter ps1 -Include '*.ps1'
```
