function Remove-Folder {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
        [switch]$Recurse
    )

    process {
        $full = Get-Path $Path
        $root = [IO.Path]::GetPathRoot($full)
        if ([IO.Path]::TrimEndingDirectorySeparator($full) -eq [IO.Path]::TrimEndingDirectorySeparator($root)) {
            throw "Refusing to remove a volume root: $full"
        }
        if (-not ([IO.Directory]::Exists($full))) {
            if (Test-Path -LiteralPath $full) { throw "Wrong path type: $full" }
            Write-Verbose "Already absent: $full"
        } elseif ($PSCmdlet.ShouldProcess($full, 'Remove folder')) {
            $item = Get-Item -LiteralPath $full -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Refusing to delete a link: $full"
            }
            [IO.Directory]::Delete($full, [bool]$Recurse)
            Write-Verbose "Removed: $full"
        }
    }
}
