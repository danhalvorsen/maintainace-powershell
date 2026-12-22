function Get-GraphDirectoryRoleMembers {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][guid]$DirectoryRoleId
    )

    process {
        Invoke-GraphRequest -Operation 'ListDirectoryRoleMembers' -TenantId $TenantId -Ids @{ DirectoryRoleId = $DirectoryRoleId }
    }
}
