#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-FragmentPath $Path
    if ([IO.Directory]::Exists($full)) {
        Write-Verbose "Already exists: $full"
        $full
    } elseif (Test-Path -LiteralPath $full) {
        throw "Conflicting path: $full"
    } elseif ($PSCmdlet.ShouldProcess($full, 'Create directory')) {
        [IO.Directory]::CreateDirectory($full) | Out-Null
        Write-Verbose "Created: $full"
        $full
    }
}
