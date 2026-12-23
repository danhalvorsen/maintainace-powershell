function Resolve-PathFromBase {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$BaseDirectory, [Parameter(Mandatory)][string]$Path, [switch]$PortableSeparators)

    if ($PortableSeparators) { $Path = $Path.Replace('\', [IO.Path]::DirectorySeparatorChar) }
    [IO.Path]::GetFullPath($Path, $BaseDirectory)
}
