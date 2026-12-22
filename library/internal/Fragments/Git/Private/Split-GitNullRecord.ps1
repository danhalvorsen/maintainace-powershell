function Split-GitNullRecord {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowEmptyString()][string]$Text)

    $Text.Split([char]0, [StringSplitOptions]::RemoveEmptyEntries)
}
