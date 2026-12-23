function New-StagingPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Directory, [string]$Extension = '.tmp')

    if ($Extension -notmatch '^\.[a-zA-Z0-9]+$') { throw "Invalid staging file extension: $Extension" }
    Join-Path $Directory ([guid]::NewGuid().ToString('N') + $Extension)
}
