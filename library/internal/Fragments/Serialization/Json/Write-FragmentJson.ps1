function Write-FragmentJson {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][Collections.IDictionary]$Value,
        [switch]$Replace
    )
    $full = Get-FragmentPath $Path
    $parent = [IO.Path]::GetDirectoryName($full)
    if (-not [IO.Directory]::Exists($parent)) { throw "Parent directory not found: $parent" }
    $json = ConvertTo-Json -InputObject $Value -Depth 100 -WarningAction Stop
    $temp = Join-Path $parent ('.json-' + [guid]::NewGuid().ToString('N') + '.tmp')
    try {
        [IO.File]::WriteAllText($temp, $json + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
        [IO.File]::Move($temp, $full, [bool]$Replace)
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}
