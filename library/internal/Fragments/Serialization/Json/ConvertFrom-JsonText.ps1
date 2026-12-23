function ConvertFrom-JsonText {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][AllowEmptyString()][string]$Text
    )

    process {
        ConvertFrom-Json -InputObject $Text -DateKind String
    }
}
