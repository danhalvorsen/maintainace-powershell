function Read-DotNetPathDocument {
    param([Parameter(Mandatory)][string]$Path)

    $file = Read-TextFile $Path -StrictUtf8
    [pscustomobject]@{ Path = $Path; Original = $file.Text; Encoding = $file.Encoding }
}
