function Get-GraphGroupTransitiveMembers {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$GroupId
    )

    process {
        Invoke-GraphRequest -Operation 'ListGroupTransitiveMembers' -TenantId $TenantId -Ids @{ GroupId = $GroupId }
    }
}
