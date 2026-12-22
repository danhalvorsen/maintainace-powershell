function Assert-GraphContinuation {
    [CmdletBinding()]
    param([string]$Link, [string]$Endpoint)

    # Only the query is opaque; a token must never redirect credentials or change resources.
    if (-not $Link.StartsWith("$Endpoint`?", [StringComparison]::OrdinalIgnoreCase) -or
        $Link.Length -le $Endpoint.Length + 1 -or $Link -match '[\s#\\]') {
        throw 'Graph continuation does not match the catalog endpoint.'
    }
    $Link
}
