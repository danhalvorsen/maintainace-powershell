function Update-GraphUser {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId,
        [Parameter(Mandatory)][hashtable]$Body
    )

    process {
        Invoke-GraphRequest -Operation 'UpdateUser' -TenantId $TenantId -Ids @{ UserId = $UserId } -Body $Body
    }
}
