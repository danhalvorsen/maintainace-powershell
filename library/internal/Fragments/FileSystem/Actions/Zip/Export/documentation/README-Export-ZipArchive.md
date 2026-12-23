# Export-ZipArchive

## Description

Creates a new zip archive from repository-relative change records and writes a
JSON manifest entry. Existing files are archived once per relative path, link
targets are skipped, and each archived record is marked with `Archived = $true`.
The archive path must not already exist. Compression is controlled with
`-CompressionLevel` (`Optimal`, `Fastest`, `NoCompression`).

## Samples

```powershell
Import-Module .\library\internal\Fragment.psm1
$changes = @(
  [pscustomobject]@{ Status = ' M'; Path = 'src/file.txt'; Archived = $false }
)
Export-ZipArchive -RepositoryRoot . -ArchivePath 'C:\temp\repo.zip' -Changes $changes
Export-ZipArchive -RepositoryRoot . -ArchivePath 'C:\temp\repo-fast.zip' -Changes $changes -CompressionLevel Fastest
```
