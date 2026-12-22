function Get-GraphUserDirectReports {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$UserId
    )

    process {
        Invoke-GraphRequest -Operation 'ListUserDirectReports' -TenantId $TenantId -Ids @{ UserId = $UserId }
    }
}
