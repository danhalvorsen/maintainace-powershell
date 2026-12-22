function Get-GraphUser {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId
    )

    process {
        Invoke-GraphRequest -Operation 'GetUser' -TenantId $TenantId -Ids @{ UserId = $UserId }
    }
}
