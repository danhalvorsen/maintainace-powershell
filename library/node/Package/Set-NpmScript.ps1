#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Command
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot '../Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../../folders/json'
}

process {
    $file = Get-NpmManifestPath $Path
    $property = 'scripts'
    if ($PSCmdlet.ShouldProcess($file, "Set npm script: $Name")) {
        & (Join-Path $jsonRoot 'Set-JsonValue.ps1') -Path $file -Key @($property, $Name) -Value $Command -Verbose:($VerbosePreference -eq 'Continue')
    }
}
