function Get-RegexPatternMatch {
    [CmdletBinding(DefaultParameterSetName = 'Pattern')]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][AllowEmptyString()][string]$Text,
        [Parameter(Mandatory, ParameterSetName = 'Pattern')][ValidateNotNullOrEmpty()][string]$Pattern,
        [Parameter(Mandatory, ParameterSetName = 'Regex')][ValidateNotNull()][Text.RegularExpressions.Regex]$Regex,
        [Parameter(ParameterSetName = 'Pattern')][switch]$CaseSensitive,
        [Parameter(ParameterSetName = 'Pattern')][switch]$Multiline
    )

    begin {
        if ($PSCmdlet.ParameterSetName -eq 'Pattern') {
            $Regex = Resolve-RegexPattern -Pattern $Pattern -CaseSensitive:$CaseSensitive -Multiline:$Multiline
        }
    }

    process {
        foreach ($match in $Regex.Matches($Text)) {
            [pscustomobject]@{
                Value = $match.Value
                Index = $match.Index
                Length = $match.Length
                Groups = @($match.Groups | ForEach-Object Value)
            }
        }
    }
}
