function Open-FileSystemPath {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path
    )

    process {
        $full = Get-Path $Path -Existing
        if ($PSCmdlet.ShouldProcess($full, 'Open filesystem path')) {
            Invoke-Item -LiteralPath $full
            $full
        }
    }
}
