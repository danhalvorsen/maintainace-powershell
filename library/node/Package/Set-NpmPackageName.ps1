#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot '../Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../../folders/json'
}

process {
    Assert-NpmPackageName $Name
    $file = Get-NpmManifestPath $Path
    if ($PSCmdlet.ShouldProcess($file, 'Set npm package name')) {
        & (Join-Path $jsonRoot 'Set-JsonValue.ps1') -Path $file -Key @('name') -Value $Name -Verbose:($VerbosePreference -eq 'Continue')
    }
}
