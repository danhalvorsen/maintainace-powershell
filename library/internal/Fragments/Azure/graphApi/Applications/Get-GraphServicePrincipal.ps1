function Get-GraphServicePrincipal {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$ServicePrincipalId
    )

    process {
        Invoke-GraphRequest -Operation 'GetServicePrincipal' -TenantId $TenantId -Ids @{ ServicePrincipalId = $ServicePrincipalId }
    }
}
