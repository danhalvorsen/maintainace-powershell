function Get-GraphRoleAssignments {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListRoleAssignments' @PSBoundParameters
}
