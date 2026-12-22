function Remove-File {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path
    )

    process {
        $full = Get-Path $Path
        if (-not ([IO.File]::Exists($full))) {
            if (Test-Path -LiteralPath $full) { throw "Wrong path type: $full" }
            Write-Verbose "Already absent: $full"
        } elseif ($PSCmdlet.ShouldProcess($full, 'Remove file')) {
            $item = Get-Item -LiteralPath $full -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Refusing to delete a link: $full"
            }
            [IO.File]::Delete($full)
            Write-Verbose "Removed: $full"
        }
    }
}
