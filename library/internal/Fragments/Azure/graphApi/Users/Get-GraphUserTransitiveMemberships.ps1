function Get-GraphUserTransitiveMemberships {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId
    )

    process {
        Invoke-GraphRequest -Operation 'ListUserTransitiveMemberships' -TenantId $TenantId -Ids @{ UserId = $UserId }
    }
}
