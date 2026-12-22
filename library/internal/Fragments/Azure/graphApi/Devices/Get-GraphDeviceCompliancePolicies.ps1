function Get-GraphDeviceCompliancePolicies {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListDeviceCompliancePolicies' @PSBoundParameters
}
