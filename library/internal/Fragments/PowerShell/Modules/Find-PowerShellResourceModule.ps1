function Find-PowerShellResourceModule {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][version]$Version,
        [Parameter(Mandatory)][string]$Repository
    )

    Find-PSResource -Name $Name -Version "[$Version]" -Repository $Repository -Type Module -ErrorAction Stop
}
