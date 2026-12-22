function Get-GraphApplicationOwners {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$ApplicationObjectId
    )

    process {
        Invoke-GraphRequest -Operation 'ListApplicationOwners' -TenantId $TenantId -Ids @{ ApplicationObjectId = $ApplicationObjectId }
    }
}
