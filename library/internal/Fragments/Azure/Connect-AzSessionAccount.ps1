function Connect-AzSessionAccount {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][ValidateScript({ $_ -ne [guid]::Empty })][guid]$TenantId,
        [Parameter(Mandatory)][ValidateScript({ $_ -ne [guid]::Empty })][guid]$SubscriptionId,
        [switch]$UseDeviceAuthentication
    )

    if ($PSCmdlet.ShouldProcess("tenant $TenantId, subscription $SubscriptionId", 'Sign in to Azure for this process')) {
        $profile = Connect-AzAccount -Tenant $TenantId.ToString() -Subscription $SubscriptionId.ToString() `
            -Scope Process -SkipContextPopulation -UseDeviceAuthentication:$UseDeviceAuthentication -Confirm:$false -ErrorAction Stop
        Assert-AzContext -Context $profile.Context -TenantId $TenantId -SubscriptionId $SubscriptionId
    }
}
