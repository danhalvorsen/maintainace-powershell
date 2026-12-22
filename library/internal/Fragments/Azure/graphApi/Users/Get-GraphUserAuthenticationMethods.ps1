function Get-GraphUserAuthenticationMethods {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId
    )

    process {
        Invoke-GraphRequest -Operation 'ListUserAuthenticationMethods' -TenantId $TenantId -Ids @{ UserId = $UserId }
    }
}
