function Get-GraphRiskyUsers {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListRiskyUsers' @PSBoundParameters
}
