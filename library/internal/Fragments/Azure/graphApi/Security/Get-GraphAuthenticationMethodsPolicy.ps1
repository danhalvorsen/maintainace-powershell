function Get-GraphAuthenticationMethodsPolicy {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'GetAuthenticationMethodsPolicy' @PSBoundParameters
}
