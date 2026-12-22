function Get-GraphGroupDelta {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [ValidateNotNull()][psobject]$Checkpoint
    )

    Invoke-GraphRequest -Operation 'GetGroupsDelta' @PSBoundParameters
}
