#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Key,
    [Parameter(Mandatory)][AllowNull()][AllowEmptyCollection()][AllowEmptyString()][object]$Value,
    [ValidateSet('Upsert', 'Create', 'Update')][string]$Mode = 'Upsert'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-FragmentPath $Path -Existing
    $document = Read-FragmentJson $full
    $parent = Find-FragmentJsonParent -Object $document -Key $Key -Create:($Mode -ne 'Update')
    $present = $parent.Contains($Key[-1])
    if ($Mode -eq 'Create' -and $present) { throw "JSON property already exists: $($Key[-1])" }
    if ($Mode -eq 'Update' -and -not $present) { throw "Missing JSON property: $($Key[-1])" }
    if ($PSCmdlet.ShouldProcess($full, "Set JSON property: $($Key -join ' / ')")) {
        $parent[$Key[-1]] = $Value
        Write-FragmentJson -Path $full -Value $document -Replace
        Write-Verbose "Updated JSON: $full"
        $full
    }
}
