function Get-GraphUserDelta {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [ValidateNotNull()][psobject]$Checkpoint
    )

    Invoke-GraphRequest -Operation 'GetUsersDelta' @PSBoundParameters
}
