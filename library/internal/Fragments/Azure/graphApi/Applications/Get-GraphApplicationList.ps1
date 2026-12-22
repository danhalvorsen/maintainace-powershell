function Get-GraphApplicationList {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListApplications' @PSBoundParameters
}
