function Read-FragmentJson {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $full = Get-FragmentPath $Path -Existing
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { throw "Not a file: $full" }
    $text = [IO.File]::ReadAllText($full)
    # JsonDocument rejects comments and trailing commas; PowerShell preserves string dates.
    $document = [System.Text.Json.JsonDocument]::Parse($text, [System.Text.Json.JsonDocumentOptions]::new())
    try {
        Assert-UniqueJsonKeys $document.RootElement
        if ($document.RootElement.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) {
            throw "Expected a JSON object: $full"
        }
        $value = ConvertFrom-Json -InputObject $text -AsHashtable -DateKind String
        return $value
    } finally { $document.Dispose() }
}
