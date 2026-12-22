function Get-GraphDevice {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$DeviceObjectId
    )

    process {
        Invoke-GraphRequest -Operation 'GetDevice' -TenantId $TenantId -Ids @{ DeviceObjectId = $DeviceObjectId }
    }
}
