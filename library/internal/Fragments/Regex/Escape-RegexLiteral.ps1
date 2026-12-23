function Escape-RegexLiteral {
    [CmdletBinding()]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline)][AllowEmptyString()][string]$Text)

    process {
        [Text.RegularExpressions.Regex]::Escape($Text)
    }
}
