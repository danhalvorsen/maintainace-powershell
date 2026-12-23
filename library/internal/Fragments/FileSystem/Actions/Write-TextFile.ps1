function Write-TextFile {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Text,
        [Text.Encoding]$Encoding = [Text.UTF8Encoding]::new($false),
        [ValidateSet('Create', 'CreateOrReplace', 'ReplaceExisting')][string]$Mode = 'Create'
    )

    $full = Get-Path $Path
    $parent = Get-PathPart $full -Part Parent
    if (-not (Test-FileSystemPath $parent -Kind Folder)) { throw "Parent directory not found: $parent" }
    if (-not $PSCmdlet.ShouldProcess($full, "Write text file ($Mode)")) { return }
    $stage = New-StagingPath $parent
    $stream = [IO.File]::Open($stage, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        try {
            $writer = [IO.StreamWriter]::new($stream, $Encoding)
            try { $writer.Write($Text) } finally { $writer.Dispose() }
        } finally { $stream.Dispose() }
        if ($Mode -eq 'ReplaceExisting') {
            [IO.File]::Replace($stage, $full, [NullString]::Value)
        } else {
            [IO.File]::Move($stage, $full, ($Mode -eq 'CreateOrReplace'))
        }
    } finally { [IO.File]::Delete($stage) }
}
