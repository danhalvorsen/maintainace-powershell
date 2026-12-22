function Get-GraphDeviceList {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListDevices' @PSBoundParameters
}
