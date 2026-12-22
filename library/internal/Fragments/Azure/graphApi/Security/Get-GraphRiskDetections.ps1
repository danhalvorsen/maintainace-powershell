function Get-GraphRiskDetections {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListRiskDetections' @PSBoundParameters
}
