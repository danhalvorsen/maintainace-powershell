function Update-GraphGroup {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$GroupId,
        [Parameter(Mandatory)][hashtable]$Body
    )

    process {
        Invoke-GraphRequest -Operation 'UpdateGroup' -TenantId $TenantId -Ids @{ GroupId = $GroupId } -Body $Body
    }
}
