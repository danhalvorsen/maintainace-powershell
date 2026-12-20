#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*$')][string]$Name,
    [Parameter(Mandatory)][version]$Version,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Repository
)
process {
    # PSResourceGet ships with supported PowerShell releases; do not install it implicitly.
    Find-PSResource -Name $Name -Version "[$Version]" -Repository $Repository -Type Module -ErrorAction Stop
}
