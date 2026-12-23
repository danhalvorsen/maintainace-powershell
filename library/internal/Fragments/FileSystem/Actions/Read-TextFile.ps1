function Read-TextFile {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [switch]$StrictUtf8)

    $full = Get-Path $Path -Existing
    if (-not (Test-FileSystemPath $full -Kind File)) { throw "Not a file: $full" }
    $reader = [IO.StreamReader]::new($full, [Text.UTF8Encoding]::new($false, [bool]$StrictUtf8), $true)
    try {
        [pscustomobject]@{ Path = $full; Text = $reader.ReadToEnd(); Encoding = $reader.CurrentEncoding }
    } finally { $reader.Dispose() }
}
