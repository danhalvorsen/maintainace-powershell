function Resolve-GraphOperation {
    [CmdletBinding()]
    param([string]$Operation, [hashtable]$Ids, [hashtable]$Body)

    $catalog = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot '../Endpoints.psd1')
    if (-not $catalog.ContainsKey($Operation)) { throw "Unknown Graph operation: $Operation" }
    $entry = $catalog[$Operation]
    $base = 'https://graph.microsoft.com/v1.0'
    $path = $entry.Path
    $keys = @([regex]::Matches($path, '\{(\w+)\}') | ForEach-Object { $_.Groups[1].Value })
    if ($entry.Body -eq 'MemberReference') { $keys += 'MemberId' }
    foreach ($key in $Ids.Keys) {
        if ($key -notin $keys) { throw "Unexpected identifier '$key' for $Operation." }
    }
    foreach ($key in $keys) {
        $id = [guid]::Empty
        if (-not [guid]::TryParse([string]$Ids[$key], [ref]$id) -or $id -eq [guid]::Empty) {
            throw "$Operation requires a non-empty GUID for $key."
        }
        $path = $path.Replace("{$key}", $id.ToString())
    }
    if ($entry.Body -eq 'Object') {
        if (-not $Body.Count) { throw "$Operation requires a non-empty object body." }
    } elseif ($null -ne $Body) {
        throw "$Operation does not accept a caller-supplied body."
    } elseif ($entry.Body -eq 'MemberReference') {
        $Body = @{'@odata.id' = "$base/directoryObjects/$([guid]$Ids.MemberId)"}
    }
    [pscustomobject]@{Method=$entry.Method; Uri="$base$path"; Result=$entry.Result; Body=$Body}
}
