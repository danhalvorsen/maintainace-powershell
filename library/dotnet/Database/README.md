# SQL Server database operations

Use [Export-SqlDatabaseSchema](documentation/README-Export-SqlDatabaseSchema.md) to extract a schema without table data using the SqlPackage .NET tool.

For schema **and data**, [export a BACPAC](documentation/README-Export-SqlDatabaseBacpac.md)
with all or selected tables' data, then [import it](documentation/README-Import-SqlDatabaseBacpac.md)
into a new or empty database. Unlike a `.sql` script or the schema-only `.dacpac` produced by
the extraction command, a `.bacpac` is a logical data-transfer package, not a native SQL Server backup.
