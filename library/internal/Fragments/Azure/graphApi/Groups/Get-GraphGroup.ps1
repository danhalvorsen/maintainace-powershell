function Get-GraphGroup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$GroupId
    )

    process {
        Invoke-GraphRequest -Operation 'GetGroup' -TenantId $TenantId -Ids @{ GroupId = $GroupId }
    }
}
