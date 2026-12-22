function Get-GraphSignIns {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListSignIns' @PSBoundParameters
}
