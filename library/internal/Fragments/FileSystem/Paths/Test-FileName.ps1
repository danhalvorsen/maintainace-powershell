function Test-FileName {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowEmptyString()][string]$Name)

    -not [string]::IsNullOrWhiteSpace($Name) -and $Name -notin '.', '..' -and
        $Name -notmatch '[\\/]' -and $Name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -lt 0
}
