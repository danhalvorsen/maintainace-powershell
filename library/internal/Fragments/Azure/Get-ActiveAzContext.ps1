function Get-ActiveAzContext {
    [CmdletBinding()]
    param(
        [switch]$ListAvailable,
        [ValidateScript({ $_ -ne [guid]::Empty })][guid]$TenantId
    )

    foreach ($context in (Get-AzContext -ListAvailable:$ListAvailable -ErrorAction Stop)) {
        if (-not $PSBoundParameters.ContainsKey('TenantId') -or $context.Tenant.Id -eq $TenantId.ToString()) {
            $context
        }
    }
}
