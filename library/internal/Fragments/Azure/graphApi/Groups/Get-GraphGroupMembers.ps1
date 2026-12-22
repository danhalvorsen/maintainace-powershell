function Get-GraphGroupMembers {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$GroupId
    )

    process {
        Invoke-GraphRequest -Operation 'ListGroupMembers' -TenantId $TenantId -Ids @{ GroupId = $GroupId }
    }
}
