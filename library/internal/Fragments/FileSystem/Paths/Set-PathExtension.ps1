function Set-PathExtension {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$Extension)

    [IO.Path]::ChangeExtension($Path, $Extension)
}
