function Get-GraphAuthorizationPolicy {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'GetAuthorizationPolicy' @PSBoundParameters
}
