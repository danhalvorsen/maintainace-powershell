function Get-File {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
        [string]$Pattern = '*',
        [switch]$Recurse,
        [switch]$IncludeFileLinks
    )

    process {
        $full = Get-Path $Path -Existing
        if (-not (Test-Path -LiteralPath $full -PathType Container)) { throw "Not a directory: $full" }
        Get-ChildItem -LiteralPath $full -File -Recurse:$Recurse |
            Where-Object { $_.Name -like $Pattern -and ($IncludeFileLinks -or -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)) } |
            Sort-Object FullName -CaseSensitive |
            Select-Object -ExpandProperty FullName
    }
}
