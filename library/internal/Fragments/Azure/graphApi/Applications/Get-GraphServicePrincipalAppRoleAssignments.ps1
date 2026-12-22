function Get-GraphServicePrincipalAppRoleAssignments {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$ServicePrincipalId
    )

    process {
        Invoke-GraphRequest -Operation 'ListServicePrincipalAppRoleAssignments' -TenantId $TenantId -Ids @{ ServicePrincipalId = $ServicePrincipalId }
    }
}
