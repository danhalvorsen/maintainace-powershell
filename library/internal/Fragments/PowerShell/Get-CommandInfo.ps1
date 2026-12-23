function Get-CommandInfo {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Name)

    Get-Command -Name $Name
}
