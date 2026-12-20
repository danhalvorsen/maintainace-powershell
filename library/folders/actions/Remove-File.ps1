#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-FragmentPath $Path
    if (-not ([IO.File]::Exists($full))) {
        if (Test-Path -LiteralPath $full) { throw "Wrong path type: $full" }
        Write-Verbose "Already absent: $full"
    } elseif ($PSCmdlet.ShouldProcess($full, 'Remove file')) {
        $item = Get-Item -LiteralPath $full -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Refusing to delete a link: $full"
        }
        [IO.File]::Delete($full)
        Write-Verbose "Removed: $full"
    }
}
