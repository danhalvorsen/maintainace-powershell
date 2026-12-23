function Copy-File {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
        [Parameter(Mandatory, Position = 1)][string]$Destination,
        [switch]$Overwrite
    )

    process {
        $source = Get-Path $Path -Existing
        $target = Get-Path $Destination
        if (-not [IO.File]::Exists($source)) { throw "Not a file: $source" }
        if ([IO.Directory]::Exists($target)) { throw "Destination must be a file path: $target" }
        if (-not [IO.Directory]::Exists((Get-PathPart $target -Part Parent -PreserveTrailingSeparator))) {
            throw "Destination directory does not exist: $target"
        }
        if ([IO.File]::Exists($target) -and -not $Overwrite) {
            Write-Verbose "Preserved: $target"
            $target
        } elseif ($PSCmdlet.ShouldProcess($target, "Copy file from $source")) {
            [IO.File]::Copy($source, $target, [bool]$Overwrite)
            Write-Verbose "Copied: $target"
            $target
        }
    }
}
