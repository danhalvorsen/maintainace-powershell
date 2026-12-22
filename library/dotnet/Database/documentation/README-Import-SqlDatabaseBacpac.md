# Import-SqlDatabaseBacpac.ps1

## Description

Imports an existing `.bacpac` into the explicitly named SQL Server database using
[SqlPackage Import](https://learn.microsoft.com/en-us/sql/tools/sqlpackage/sqlpackage-import)
and the current Windows identity. Install the [SqlPackage tool](README-Export-SqlDatabaseSchema.md)
before running. The destination must be new or empty; this is not a merge or replacement
of a populated database. The account needs permission to create or populate the destination.
Accepts `-SourcePath` from the pipeline. On CLI success returns a record containing
`ServerName`, `DatabaseName` and the absolute `SourcePath`. Errors propagate; a failed
import may leave a partially created database for the operator to inspect.

## Samples

From the repository root, preview the target. Remove `-WhatIf` to import with confirmation:

```powershell
'.\DPH_ORG.bacpac' | .\library\dotnet\Database\Import-SqlDatabaseBacpac.ps1 `
    -ServerName localhost -DatabaseName DPH_ORG_Test -WhatIf
```
