function Split-PortablePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
        [switch]$SkipEmpty
    )

    process {
        $parts = $Path -split '[\\/]'
        if ($SkipEmpty) { $parts | Where-Object { $_ } } else { $parts }
    }
}
