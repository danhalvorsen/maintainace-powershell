function Get-GraphRoleDefinitions {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListRoleDefinitions' @PSBoundParameters
}
