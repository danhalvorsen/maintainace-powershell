function Export-ZipArchive {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$RepositoryRoot,
        [Parameter(Mandatory)][string]$ArchivePath,
        [Parameter(Mandatory)][ValidateNotNull()][object[]]$Changes,
        [ValidateNotNullOrWhiteSpace()][string]$ManifestEntryName = '__git-changes-manifest.json',
        [ValidateSet('Optimal','Fastest','NoCompression')][string]$CompressionLevel = 'Optimal'
    )

    $root = Get-Path $RepositoryRoot -Existing
    $output = Get-NewOutputPath -Path $ArchivePath -Extension '.zip'
    if (@($Changes.Path) -contains $ManifestEntryName) {
        throw "Reserved archive entry conflicts: $ManifestEntryName"
    }

    if (-not $PSCmdlet.ShouldProcess($output, "Create ZIP archive from $($Changes.Count) change record(s)")) {
        return
    }

    Add-Type -AssemblyName System.IO.Compression.ZipFile
    $archive = $null
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $compression = [IO.Compression.CompressionLevel]::$CompressionLevel
    try {
        $archive = [IO.Compression.ZipFile]::Open($output, [IO.Compression.ZipArchiveMode]::Create)

        foreach ($change in $Changes) {
            $source = Join-Path $root $change.Path
            if (-not (Test-FileSystemPath $source -Kind File)) {
                continue
            }

            $metadata = Get-FileMetadata $source
            if ($metadata.IsLink) {
                Write-Warning "Skipping linked file: $($change.Path)"
                continue
            }

            if ($seen.Add($change.Path)) {
                $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $archive,
                    $metadata.Path,
                    $change.Path,
                    $compression
                )
            }

            if ($change.PSObject.Properties.Name -contains 'Archived') {
                $change.Archived = $true
            } else {
                $change | Add-Member -NotePropertyName Archived -NotePropertyValue $true
            }
        }

        $entry = $archive.CreateEntry($ManifestEntryName)
        $writer = [IO.StreamWriter]::new($entry.Open())
        try {
            $writer.Write((ConvertTo-Json -InputObject $Changes -Depth 4))
        } finally {
            $writer.Dispose()
        }

        [pscustomobject]@{
            OutputPath = $output
            ChangedPathCount = $Changes.Count
            ArchivedFileCount = $seen.Count
            ManifestEntryName = $ManifestEntryName
        }
    } catch {
        if ($archive) {
            $archive.Dispose()
            $archive = $null
        }
        if (Test-FileSystemPath $output -Kind File) {
            Remove-File -Path $output -Confirm:$false
        }
        throw
    } finally {
        if ($archive) {
            $archive.Dispose()
        }
    }
}
