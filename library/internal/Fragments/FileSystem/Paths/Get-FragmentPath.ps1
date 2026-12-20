function Get-FragmentPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [switch]$Existing)
    $provider = $null
    $drive = $null
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $Path, [ref]$provider, [ref]$drive)
    if ($provider.Name -ne 'FileSystem') { throw "Not a filesystem path: $Path" }
    if ($Existing -and -not (Test-Path -LiteralPath $resolved)) { throw "Path not found: $resolved" }
    [IO.Path]::GetFullPath($resolved)
}
