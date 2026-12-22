#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Key
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-Path $Path -Existing
    $document = Read-Json $full
    $parent = Find-JsonParent -Object $document -Key $Key -AllowMissing
    if ($null -eq $parent -or -not $parent.Contains($Key[-1])) {
        Write-Verbose "Property already absent: $($Key[-1])"
        $full
    } elseif ($PSCmdlet.ShouldProcess($full, "Remove JSON property: $($Key -join ' / ')")) {
        $parent.Remove($Key[-1])
        Write-Json -Path $full -Value $document -Replace
        $full
    }
}
