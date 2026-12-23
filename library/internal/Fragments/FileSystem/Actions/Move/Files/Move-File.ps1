function Move-File {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path,
        [Parameter(Mandatory, Position = 1)][ValidateNotNullOrEmpty()][string]$Destination,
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
            throw "Destination already exists: $target"
        }
        if ($PSCmdlet.ShouldProcess($target, "Move file from $source")) {
            [IO.File]::Move($source, $target, [bool]$Overwrite)
            Write-Verbose "Moved: $target"
            $target
        }
    }
}
