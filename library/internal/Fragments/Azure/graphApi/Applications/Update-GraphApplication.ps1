function Update-GraphApplication {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$ApplicationObjectId,
        [Parameter(Mandatory)][hashtable]$Body
    )

    process {
        Invoke-GraphRequest -Operation 'UpdateApplication' -TenantId $TenantId -Ids @{ ApplicationObjectId = $ApplicationObjectId } -Body $Body
    }
}
