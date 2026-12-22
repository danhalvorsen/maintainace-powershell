# Export-SqlDatabaseBacpac.ps1

## Description

Runs [SqlPackage Export](https://learn.microsoft.com/en-us/sql/tools/sqlpackage/sqlpackage-export)
using the current Windows identity. Specify `-ServerName`, `-DatabaseName` and a new `.bacpac`
`-TargetPath` (also accepted from the pipeline). The parent directory must exist. Returns the
absolute file path on success. Existing snapshots are not overwritten. If export fails, check
for partial output before retrying. Requires `sqlpackage` on PATH (see the
[tool setup](README-Export-SqlDatabaseSchema.md)).

By default the package includes the database schema and all table data. `-TableData` restricts
**rows exported**, not the schema: supply one schema-qualified table name per array element.
For a transactionally consistent snapshot, export from a consistent copy or prevent writes
during export. A BACPAC is compressed, **not encrypted**. Use access-controlled storage, avoid
committing it to source control, and handle temporary files as sensitive.

## Samples

From the repository root, preview a full export. Remove `-WhatIf` to write the package:

```powershell
$export = '.\library\dotnet\Database\Export-SqlDatabaseBacpac.ps1'
& $export -ServerName s2admprd278 -DatabaseName DPH_ORG -TargetPath '.\DPH_ORG.bacpac' -WhatIf
```

For the same schema with data from only two tables:

```powershell
& $export -ServerName s2admprd278 -DatabaseName DPH_ORG -TargetPath '.\DPH_ORG.Selected.bacpac' `
    -TableData 'dbo.Employee', 'dbo.Department'
```
