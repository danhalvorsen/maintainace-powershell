function Set-ActiveAzContext {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][ValidateScript({ $_ -ne [guid]::Empty })][guid]$TenantId,
        [Parameter(Mandatory)][ValidateScript({ $_ -ne [guid]::Empty })][guid]$SubscriptionId
    )

    if ($PSCmdlet.ShouldProcess("tenant $TenantId, subscription $SubscriptionId", 'Set active Azure context for this process')) {
        $context = Set-AzContext -Tenant $TenantId.ToString() -Subscription $SubscriptionId.ToString() `
            -Scope Process -Confirm:$false -ErrorAction Stop
        Assert-AzContext -Context $context -TenantId $TenantId -SubscriptionId $SubscriptionId
    }
}
