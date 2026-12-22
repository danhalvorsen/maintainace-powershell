function Get-GraphRoleAssignmentScheduleInstances {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListRoleAssignmentScheduleInstances' @PSBoundParameters
}
