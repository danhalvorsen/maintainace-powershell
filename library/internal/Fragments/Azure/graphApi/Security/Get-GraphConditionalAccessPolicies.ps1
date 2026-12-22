function Get-GraphConditionalAccessPolicies {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId
    )

    Invoke-GraphRequest -Operation 'ListConditionalAccessPolicies' @PSBoundParameters
}
