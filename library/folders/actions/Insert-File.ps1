#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][Alias('FolderName')][string]$Path,
    [Parameter(Mandatory)][string[]]$Files,
    [switch]$Overwrite
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $folder = Get-FragmentPath $Path
    $sources = @($Files | ForEach-Object {
        $source = Get-FragmentPath $_ -Existing
        if (-not [IO.File]::Exists($source)) { throw "Not a file: $source" }
        $source
    })
    if (($sources | ForEach-Object { [IO.Path]::GetFileName($_) } | Sort-Object -Unique).Count -ne $sources.Count) {
        throw 'Source filenames must be unique.'
    }
    if ($PSCmdlet.ShouldProcess($folder, 'Ensure folder and insert files')) {
        $null = & (Join-Path $PSScriptRoot 'New-Folder.ps1') -Path $folder -Verbose:($VerbosePreference -eq 'Continue')
        foreach ($source in $sources) {
            $destination = Join-Path $folder ([IO.Path]::GetFileName($source))
            $null = & (Join-Path $PSScriptRoot 'Copy-File.ps1') -Path $source -Destination $destination `
                -Overwrite:$Overwrite -Verbose:($VerbosePreference -eq 'Continue')
        }
        $folder
    }
}
