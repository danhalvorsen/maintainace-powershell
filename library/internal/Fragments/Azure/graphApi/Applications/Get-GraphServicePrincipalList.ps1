function Get-GraphServicePrincipalList {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListServicePrincipals' @PSBoundParameters
}
