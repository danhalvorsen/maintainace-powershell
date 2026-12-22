function Get-GraphCurrentUser {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'GetMe' @PSBoundParameters
}
