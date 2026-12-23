function Get-ProviderChildItem {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)

    Get-ChildItem -LiteralPath $Path
}
