function Get-GraphUserMemberships {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId
    )

    process {
        Invoke-GraphRequest -Operation 'ListUserMemberships' -TenantId $TenantId -Ids @{ UserId = $UserId }
    }
}
