function Get-GraphGroupList {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListGroups' @PSBoundParameters
}
