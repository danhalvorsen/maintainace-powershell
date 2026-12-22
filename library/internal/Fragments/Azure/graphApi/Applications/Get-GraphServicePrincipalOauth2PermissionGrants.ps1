function Get-GraphServicePrincipalOauth2PermissionGrants {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$ServicePrincipalId
    )

    process {
        Invoke-GraphRequest -Operation 'ListServicePrincipalOauth2PermissionGrants' -TenantId $TenantId -Ids @{ ServicePrincipalId = $ServicePrincipalId }
    }
}
