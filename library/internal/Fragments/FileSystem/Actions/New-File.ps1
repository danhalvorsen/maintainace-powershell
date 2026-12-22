function New-File {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
        [string]$Content = ''
    )

    process {
        $full = Get-Path $Path
        if ([IO.File]::Exists($full)) {
            Write-Verbose "Already exists: $full"
            $full
        } elseif (Test-Path -LiteralPath $full) {
            throw "Conflicting path: $full"
        } elseif ($PSCmdlet.ShouldProcess($full, 'Create file')) {
            $bytes = [Text.Encoding]::UTF8.GetBytes($Content)
            $stream = [IO.File]::Open($full, [IO.FileMode]::CreateNew)
            try { $stream.Write($bytes, 0, $bytes.Length) }
            finally { $stream.Dispose() }
            Write-Verbose "Created: $full"
            $full
        }
    }
}
