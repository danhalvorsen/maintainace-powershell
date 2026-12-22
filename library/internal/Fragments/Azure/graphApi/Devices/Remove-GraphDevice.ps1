function Remove-GraphDevice {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$DeviceObjectId
    )

    process {
        Invoke-GraphRequest -Operation 'DeleteDevice' -TenantId $TenantId -Ids @{ DeviceObjectId = $DeviceObjectId }
    }
}
