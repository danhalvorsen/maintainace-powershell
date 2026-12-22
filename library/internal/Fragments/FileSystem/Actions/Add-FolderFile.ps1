function Add-FolderFile {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][Alias('FolderName')][string]$Path,
        [Parameter(Mandatory)][string[]]$Files,
        [switch]$Overwrite
    )

    process {
        $folder = Get-Path $Path
        $sources = @($Files | ForEach-Object {
            $source = Get-Path $_ -Existing
            if (-not [IO.File]::Exists($source)) { throw "Not a file: $source" }
            $source
        })
        if (@($sources | Get-PathPart | Sort-Object -Unique).Count -ne $sources.Count) {
            throw 'Source filenames must be unique.'
        }
        if ($PSCmdlet.ShouldProcess($folder, 'Ensure folder and insert files')) {
            $null = Fragment\New-Folder -Path $folder -Confirm:$false -Verbose:($VerbosePreference -eq 'Continue')
            foreach ($source in $sources) {
                $destination = Join-Path $folder (Get-PathPart $source)
                $null = Fragment\Copy-File -Path $source -Destination $destination `
                    -Overwrite:$Overwrite -Confirm:$false -Verbose:($VerbosePreference -eq 'Continue')
            }
            $folder
        }
    }
}
