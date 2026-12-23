#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*$')][string]$Name,
    [Parameter(Mandatory)][version]$Version,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Repository
)
process {
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    # PSResourceGet ships with supported PowerShell releases; do not install it implicitly.
    Find-PowerShellResourceModule -Name $Name -Version $Version -Repository $Repository
}
