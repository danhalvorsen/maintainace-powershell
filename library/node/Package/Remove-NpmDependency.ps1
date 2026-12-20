#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name,
    [ValidateSet('Runtime', 'Development')][string]$Kind = 'Runtime'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot '../Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../../folders/json'
}

process {
    $file = Get-NpmManifestPath $Path
    $property = if ($Kind -eq 'Development') { 'devDependencies' } else { 'dependencies' }
    if ($PSCmdlet.ShouldProcess($file, "Remove npm dependency: $Name")) {
        & (Join-Path $jsonRoot 'Remove-JsonValue.ps1') -Path $file -Key @($property, $Name) -Verbose:($VerbosePreference -eq 'Continue')
    }
}
