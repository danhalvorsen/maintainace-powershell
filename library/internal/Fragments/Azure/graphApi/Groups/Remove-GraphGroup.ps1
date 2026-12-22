function Remove-GraphGroup {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$GroupId
    )

    process {
        Invoke-GraphRequest -Operation 'DeleteGroup' -TenantId $TenantId -Ids @{ GroupId = $GroupId }
    }
}
