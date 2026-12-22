# Update-DotNetSolutionAfterModificationFolders.ps1

## Description

Pass an existing `.sln` or `.slnx` through the pipeline and supply one or more
existing directories via `-ModifiedFolder`. The caller identifies the changes;
the script does not inspect Git or timestamps. It refreshes existing member
projects under those folders and the nearest enclosing member project(s) for
changes inside a project. Overlapping inputs refresh each project only once.
Before refreshing, it checks for relocated C#, F# and VB projects and broken
literal `ProjectReference` includes. It searches the supplied directories for
the same project filename, skipping links, `bin`, `obj`, `artifacts`, `.git`,
`.vs` and `node_modules`. If a required target is missing or ambiguous, it stops
before writing. Renames need manual resolution. It does not add new members.

When repairs are needed, the command patches the recorded paths instead of
removing and re-adding projects. This preserves project IDs, solution folders
and unrelated metadata. It checks incoming references in member project files
under the solution directory, including owners outside the selected folders.
It does not rewrite external projects, imported build files, expressions or
wildcards. The preview lists each old and new path. Run with exclusive write
access: files are replaced individually, not as a multi-file transaction.
Use `-RepairOnly` to leave an already repaired solution untouched; without it,
the existing refresh behavior below applies when no repairs are needed.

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

After moving project directories, preview repairs from the common search root:

```powershell
.\dotnet\Solution\Update-DotNetSolutionAfterModificationFolders.ps1 `
    -Solution 'C:\src\App\App.slnx' -ModifiedFolder 'C:\src\App' -RepairOnly -WhatIf
```

Remove `-WhatIf` to apply; repeat with `-RepairOnly` for a no-write check.

From the library root, preview a refresh after edits in two folders:

```powershell
'C:\src\App\App.slnx' | .\dotnet\Solution\Update-DotNetSolutionAfterModificationFolders.ps1 `
    -ModifiedFolder 'C:\src\App\Api\Controllers', 'C:\src\App\Worker' -WhatIf
```

Omit `-WhatIf` to apply the refresh; use `-Confirm` for an interactive preview
and approval of the selected group.
