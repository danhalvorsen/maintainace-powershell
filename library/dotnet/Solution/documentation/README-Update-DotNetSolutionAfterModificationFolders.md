# Update-DotNetSolutionAfterModificationFolders.ps1

## Description

Pass an existing `.sln` or `.slnx` through the pipeline and supply one or more
existing directories via `-ModifiedFolder`. The caller identifies the changes;
the script does not inspect Git or timestamps. It refreshes existing member
projects under those folders and the nearest enclosing member project(s) for
changes inside a project. Overlapping inputs refresh each project only once.
It does not add newly discovered projects or guess replacements for moved files.

The script validates selected project paths, then uses the existing solution
remove and add commands on a temporary sibling copy. It restores logical folder
placement (including the solution root) and does not add referenced projects.
For legacy solutions the CLI migrates a temporary copy only to read placement;
the delivered solution remains `.sln`. Requires a writable solution directory
and a .NET SDK supporting `dotnet sln add --include-references false`.

Returns the absolute solution path once on success, including no matches.
`-WhatIf` lists matching projects without writing. CLI failures leave the original
solution in place. As with manual `dotnet sln remove` and `add`, project-specific
solution metadata such as custom build configurations can be regenerated; review
the solution diff. Run with exclusive write access to the solution.

## Samples

From the library root, preview a refresh after edits in two folders:

```powershell
'C:\src\App\App.slnx' | .\dotnet\Solution\Update-DotNetSolutionAfterModificationFolders.ps1 `
    -ModifiedFolder 'C:\src\App\Api\Controllers', 'C:\src\App\Worker' -WhatIf
```

Omit `-WhatIf` to apply the refresh; use `-Confirm` for an interactive preview
and approval of the selected group.
