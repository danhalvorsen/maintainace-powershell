#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
    [string]$Pattern = '*',
    [switch]$Recurse
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $full = Get-FragmentPath $Path -Existing
    if (-not (Test-Path -LiteralPath $full -PathType Container)) { throw "Not a directory: $full" }
    Get-ChildItem -LiteralPath $full -Directory -Recurse:$Recurse |
        Where-Object { $_.Name -like $Pattern -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        Sort-Object FullName -CaseSensitive |
        Select-Object -ExpandProperty FullName
}
