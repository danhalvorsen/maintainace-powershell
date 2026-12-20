#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name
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
    if ($PSCmdlet.ShouldProcess($folder, "npm run $Name")) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command npm -Arguments @('--prefix', $folder, 'run', $Name) |
            ForEach-Object { Write-Verbose $_ }
        $file
    }
}
