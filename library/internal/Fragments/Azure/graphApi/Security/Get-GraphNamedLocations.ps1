function Get-GraphNamedLocations {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListNamedLocations' @PSBoundParameters
}
