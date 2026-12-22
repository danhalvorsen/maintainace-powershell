function Get-GraphGroupOwners {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$GroupId
    )

    process {
        Invoke-GraphRequest -Operation 'ListGroupOwners' -TenantId $TenantId -Ids @{ GroupId = $GroupId }
    }
}
