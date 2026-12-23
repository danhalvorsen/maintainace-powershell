function Get-PathComparison {
    [CmdletBinding()]
    param()

    if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
}
