function Get-GraphDirectoryRoles {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListDirectoryRoles' @PSBoundParameters
}
