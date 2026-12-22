function Get-GraphApplication {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$ApplicationObjectId
    )

    process {
        Invoke-GraphRequest -Operation 'GetApplication' -TenantId $TenantId -Ids @{ ApplicationObjectId = $ApplicationObjectId }
    }
}
