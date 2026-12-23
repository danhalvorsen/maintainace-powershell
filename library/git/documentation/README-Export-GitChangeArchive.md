# Export-GitChangeArchive

## Description

Builds a zip archive for current Git working-tree changes and writes
`__git-changes-manifest.json` into the archive. The command returns an object
with output path and archive counts. It emits no output when there are no
working-tree changes. Use `-CompressionLevel` to choose `Optimal`, `Fastest`
or `NoCompression`.

## Samples

```powershell
.\library\git\Export-GitChangeArchive.ps1
.\library\git\Export-GitChangeArchive.ps1 -RepositoryPath C:\src\repo -DestinationPath C:\temp\repo.zip
.\library\git\Export-GitChangeArchive.ps1 -CompressionLevel Fastest
```
