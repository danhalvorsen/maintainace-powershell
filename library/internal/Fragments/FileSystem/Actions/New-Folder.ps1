function New-Folder {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path
    )

    process {
        $full = Get-Path $Path
        if ([IO.Directory]::Exists($full)) {
            Write-Verbose "Already exists: $full"
            $full
        } elseif (Test-Path -LiteralPath $full) {
            throw "Conflicting path: $full"
        } elseif ($PSCmdlet.ShouldProcess($full, 'Create directory')) {
            [IO.Directory]::CreateDirectory($full) | Out-Null
            Write-Verbose "Created: $full"
            $full
        }
    }
}
