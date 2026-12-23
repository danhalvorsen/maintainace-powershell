function Read-Json {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    $file = Read-TextFile $Path
    $full = $file.Path
    $text = $file.Text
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
