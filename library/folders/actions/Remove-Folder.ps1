#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
    [switch]$Recurse
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-FragmentPath $Path
    $root = [IO.Path]::GetPathRoot($full)
    if ([IO.Path]::TrimEndingDirectorySeparator($full) -eq [IO.Path]::TrimEndingDirectorySeparator($root)) {
        throw "Refusing to remove a volume root: $full"
    }
    if (-not ([IO.Directory]::Exists($full))) {
        if (Test-Path -LiteralPath $full) { throw "Wrong path type: $full" }
        Write-Verbose "Already absent: $full"
    } elseif ($PSCmdlet.ShouldProcess($full, 'Remove folder')) {
        $item = Get-Item -LiteralPath $full -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Refusing to delete a link: $full"
        }
        [IO.Directory]::Delete($full, [bool]$Recurse)
        Write-Verbose "Removed: $full"
    }
}
