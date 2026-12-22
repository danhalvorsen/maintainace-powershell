function New-GraphUser {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory)][hashtable]$Body
    )

    Invoke-GraphRequest -Operation 'CreateUser' @PSBoundParameters
}
