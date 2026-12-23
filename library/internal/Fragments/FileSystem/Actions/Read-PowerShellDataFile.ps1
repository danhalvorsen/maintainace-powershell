function Read-PowerShellDataFile {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)

    Import-PowerShellDataFile -LiteralPath (Get-Path $Path -Existing) -ErrorAction Stop
}
