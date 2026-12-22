function Get-GraphDirectoryAudits {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListDirectoryAudits' @PSBoundParameters
}
