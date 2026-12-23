# concat.ps1

## Description

Composes traversal, default source selection and snapshot writing. Root defaults to the current filesystem directory; relative OutputPath is relative to Root. Include and Exclude narrow the default policy with relative-path wildcards. `ExcludeDirectories` and `ExcludeDirectoryContaining` add extra traversal pruning on top of the default policy. Excludes common dependency directories, NuGet cache-marker folders, previous repo-concat snapshots, the output itself, and known potentially sensitive filename patterns. Includes .NET project files and PowerShell manifests. Preserves the original Wrote message on success; WhatIf performs no writes. The filename-based exclusions do not guarantee absence of secrets; review output before sharing.

## Samples

From the repository root:

```powershell
.\concat.ps1 -Root 'C:\src\graph' -OutputPath repo-concat.txt -Include '*.cs','*.csproj','*.slnx' -ExcludeDirectories node_modules,packages -WhatIf
```
