function Write-Json {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][Collections.IDictionary]$Value,
        [switch]$Replace
    )
    $json = ConvertTo-Json -InputObject $Value -Depth 100 -WarningAction Stop
    $mode = if ($Replace) { 'CreateOrReplace' } else { 'Create' }
    Write-TextFile -Path $Path -Text ($json + [Environment]::NewLine) -Mode $mode
}
