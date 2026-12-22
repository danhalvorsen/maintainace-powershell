function Get-GraphManagedDevices {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListManagedDevices' @PSBoundParameters
}
