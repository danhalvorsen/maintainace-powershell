#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [switch]$Clean
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot 'Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../folders/json'
}

process {
    $file = Get-NpmManifestPath $Path
    $folder = [IO.Path]::GetDirectoryName($file)
    $action = if ($Clean) { 'ci' } else { 'install' }
    if ($PSCmdlet.ShouldProcess($folder, "npm $action")) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command npm -Arguments @('--prefix', $folder, $action) |
            ForEach-Object { Write-Verbose $_ }
        $file
    }
}
