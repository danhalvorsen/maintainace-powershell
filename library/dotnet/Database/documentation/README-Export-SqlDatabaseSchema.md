# Export-SqlDatabaseSchema.ps1

## Description

Runs [SqlPackage Extract](https://learn.microsoft.com/en-us/sql/tools/sqlpackage/sqlpackage-extract)
using the current Windows identity. The account needs permission to read the database schema.
The command does not publish to the server, supply passwords, disable certificate validation,
or extract table data. Schema definitions themselves may contain sensitive information.
For schema **and** data, use [Export-SqlDatabaseBacpac](README-Export-SqlDatabaseBacpac.md) instead.

Specify `-ServerName`, `-DatabaseName` and a new `-TargetPath` (also accepted from the pipeline).
The parent directory must exist. `-ExtractTarget` controls the output:

| Target | Output |
| --- | --- |
| `SchemaObjectType` (default) | Directory of SQL files grouped by schema and object type |
| `Schema` | Directory grouped by schema |
| `ObjectType` | Directory grouped by object type |
| `Flat` | One directory of individual SQL files |
| `File` | One `.sql` file |
| `DacPac` | One `.dacpac` file |

Returns the absolute output path on success. Use a fresh destination for each snapshot:
existing files and directories are never intentionally overwritten or merged. If the tool
fails, inspect any partial output before retrying. `-WhatIf` previews without contacting
SQL Server or writing files; `-Verbose` shows CLI progress.

## Samples

Install **once** if `sqlpackage` is not on your path, or explicitly update an existing installation:

```powershell
dotnet tool install --global Microsoft.SqlPackage
# To update instead: dotnet tool update --global Microsoft.SqlPackage
sqlpackage /Version
```

From the repository root, preview a folder suitable for version control and ScriptDom analysis.
Remove `-WhatIf` when ready to extract:

```powershell
$export = '.\library\dotnet\Database\Export-SqlDatabaseSchema.ps1'
& $export -ServerName s2admprd278 -DatabaseName DPH_ORG -TargetPath '.\DPH_ORG' -WhatIf
```

For one SQL script instead:

```powershell
& $export -ServerName s2admprd278 -DatabaseName DPH_ORG -TargetPath '.\DPH_ORG.Schema.sql' -ExtractTarget File
```
