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
    $full = Get-FragmentPath $Path -Existing
    $document = Read-FragmentJson $full
    $parent = Find-FragmentJsonParent -Object $document -Key $Key -AllowMissing
    if ($null -eq $parent -or -not $parent.Contains($Key[-1])) {
        Write-Verbose "Property already absent: $($Key[-1])"
        $full
    } elseif ($PSCmdlet.ShouldProcess($full, "Remove JSON property: $($Key -join ' / ')")) {
        $parent.Remove($Key[-1])
        Write-FragmentJson -Path $full -Value $document -Replace
        $full
    }
}
