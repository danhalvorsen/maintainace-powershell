function Test-FileSystemPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
        [ValidateSet('Any', 'File', 'Folder')][string]$Kind = 'Any'
    )

    process {
        $full = Get-Path $Path
        switch ($Kind) {
            'Any'    { Test-Path -LiteralPath $full }
            'File'   { Test-Path -LiteralPath $full -PathType Leaf }
            'Folder' { Test-Path -LiteralPath $full -PathType Container }
        }
    }
}
