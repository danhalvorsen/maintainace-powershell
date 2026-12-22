function Update-GraphDevice {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$DeviceObjectId,
        [Parameter(Mandatory)][hashtable]$Body
    )

    process {
        Invoke-GraphRequest -Operation 'UpdateDevice' -TenantId $TenantId -Ids @{ DeviceObjectId = $DeviceObjectId } -Body $Body
    }
}
