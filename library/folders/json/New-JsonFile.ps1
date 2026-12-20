#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][AllowEmptyCollection()][Collections.IDictionary]$Value
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-FragmentPath $Path
    if (Test-Path -LiteralPath $full) { throw "Already exists: $full" }
    if ($PSCmdlet.ShouldProcess($full, 'Create JSON file')) {
        Write-FragmentJson -Path $full -Value $Value
        Write-Verbose "Created JSON: $full"
        $full
    }
}
