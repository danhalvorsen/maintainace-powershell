function Get-GraphUserManager {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId
    )

    process {
        Invoke-GraphRequest -Operation 'GetUserManager' -TenantId $TenantId -Ids @{ UserId = $UserId }
    }
}
