#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Version,
    [ValidateSet('Runtime', 'Development')][string]$Kind = 'Runtime'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../../folders/json'
}

process {
    Assert-NpmPackageName $Name
    $file = Get-NpmManifestPath $Path
    $key = @(Get-NpmDependencyKey -Kind $Kind -Name $Name)
    if ($PSCmdlet.ShouldProcess($file, "Set npm dependency: $Name")) {
        & (Join-Path $jsonRoot 'Set-JsonValue.ps1') -Path $file -Key $key -Value $Version -Verbose:($VerbosePreference -eq 'Continue')
    }
}
