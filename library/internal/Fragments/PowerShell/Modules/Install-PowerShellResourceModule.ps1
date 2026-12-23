function Install-PowerShellResourceModule {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$Resource,
        [Parameter(Mandatory)][ValidateSet('CurrentUser', 'AllUsers')][string]$Scope,
        [Parameter(Mandatory)][string]$Repository
    )

    Install-PSResource -InputObject $Resource -Scope $Scope -Repository $Repository -ErrorAction Stop -Confirm:$false
}
