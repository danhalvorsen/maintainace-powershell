function Resolve-RegexPattern {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)][ValidateNotNullOrEmpty()][string]$Pattern,
        [switch]$CaseSensitive,
        [switch]$Multiline
    )

    $options = [Text.RegularExpressions.RegexOptions]::CultureInvariant
    if (-not $CaseSensitive) {
        $options = $options -bor [Text.RegularExpressions.RegexOptions]::IgnoreCase
    }
    if ($Multiline) {
        $options = $options -bor [Text.RegularExpressions.RegexOptions]::Multiline
    }

    [Text.RegularExpressions.Regex]::new($Pattern, $options)
}
