function Assert-AzContext {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)][ValidateNotNull()][object]$Context,
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory)][guid]$SubscriptionId
    )

    process {
        if ($TenantId -eq [guid]::Empty -or $SubscriptionId -eq [guid]::Empty) {
            throw 'Expected tenant and subscription IDs must be non-empty GUIDs.'
        }
        if ((Get-AzTenantId -Context $Context) -ne $TenantId) {
            throw "Azure context does not identify the expected tenant '$TenantId'."
        }
        if ((Get-AzSubscriptionId -Context $Context) -ne $SubscriptionId) {
            throw "Azure context does not identify the expected subscription '$SubscriptionId'."
        }
        $Context
    }
}
