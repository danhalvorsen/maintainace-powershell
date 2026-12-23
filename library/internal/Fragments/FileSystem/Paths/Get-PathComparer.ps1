function Get-PathComparer {
    [CmdletBinding()]
    param()

    if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
}
