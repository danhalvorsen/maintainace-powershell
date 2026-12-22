function Remove-GraphGroupMember {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)][guid]$GroupId,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)][guid]$MemberId
    )

    process {
        Invoke-GraphRequest -Operation 'RemoveGroupMember' -TenantId $TenantId -Ids @{ GroupId = $GroupId; MemberId = $MemberId }
    }
}
