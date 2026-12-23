function Get-AvailablePowerShellModule {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name
    )

    Get-Module -ListAvailable -Name $Name -ErrorAction Stop
}
