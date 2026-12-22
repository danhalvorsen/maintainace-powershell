function Get-AccessibleAzSubscription {
    [CmdletBinding()]
    param(
        [ValidateScript({ $_ -ne [guid]::Empty })][guid]$TenantId,
        [Parameter(ValueFromPipeline)][ValidateNotNull()][object]$Context
    )

    process {
        $arguments = @{}
        if ($PSBoundParameters.ContainsKey('TenantId')) { $arguments.TenantId = $TenantId.ToString() }
        if ($PSBoundParameters.ContainsKey('Context')) { $arguments.DefaultProfile = $Context }
        Get-AzSubscription @arguments -ErrorAction Stop
    }
}
